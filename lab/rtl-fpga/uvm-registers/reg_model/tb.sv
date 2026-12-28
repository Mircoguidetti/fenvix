// U3: UVM's register model (uvm_reg_block, UVM_BACKDOOR) on chips/dev.v, the same bench with the chip and with the wrapper. Every
// line that begins with REG must be the same (prova_reg_model.py). With +MEMORY it also writes words of a memory, with the chip that uses them.
package dev_regs;
  import uvm_pkg::*;
  class field_reg extends uvm_reg;
    `uvm_object_utils(field_reg)
    uvm_reg_field value;
    function new(string name = "field_reg"); super.new(name, 64, UVM_NO_COVERAGE); endfunction
    function void make(uvm_reg_block block, int width, string path);
      value = uvm_reg_field::type_id::create("value");
      configure(block, null, "");
      value.configure(this, width, 0, "RW", 0, 0, 1, 1, 0);         // not volatile, or `mirror` would not compare
      add_hdl_path_slice(path, 0, width);
    endfunction
  endclass
  // two fields in one register, on two registers of the chip
  class pair_reg extends uvm_reg;
    `uvm_object_utils(pair_reg)
    uvm_reg_field low, high;
    function new(string name = "pair_reg"); super.new(name, 64, UVM_NO_COVERAGE); endfunction
    function void make(uvm_reg_block block);
      low = uvm_reg_field::type_id::create("low"); high = uvm_reg_field::type_id::create("high");
      configure(block, null, "");
      low.configure(this, 8, 0, "RW", 0, 0, 1, 1, 0); high.configure(this, 8, 8, "RW", 0, 0, 1, 1, 0);
      add_hdl_path_slice("twin1", 0, 8); add_hdl_path_slice("twin2", 8, 8);
    endfunction
  endclass
  class dev_block extends uvm_reg_block;
    `uvm_object_utils(dev_block)
    field_reg regs [string]; pair_reg pair; uvm_mem n;
    function new(string name = "dev_block"); super.new(name, UVM_NO_COVERAGE); endfunction
    function void add(string name, int width, string path);
      regs[name] = field_reg::type_id::create(name); regs[name].make(this, width, path);
      default_map.add_reg(regs[name], 8 * regs.num(), "RW");
    endfunction
    function void build();
      default_map = create_map("map", 0, 8, UVM_LITTLE_ENDIAN);
      add("a", 8, "a"); add("w", 40, "w"); add("rev", 8, "rev"); add("big", 1, "big"); add("q", 8, "q");
      add("sub_r", 8, "u.r"); add("gen_c", 4, "g[1].c");
      pair = pair_reg::type_id::create("pair"); pair.make(this); default_map.add_reg(pair, 'h200, "RW");
      n = new("n", 4, 8, "RW", UVM_NO_COVERAGE); n.configure(this, "n"); default_map.add_mem(n, 'h400, "RW");
      add_hdl_path("tb.dut");
      lock_model();
    endfunction
  endclass
endpackage
module tb;
  import uvm_pkg::*; import dev_regs::*;
  bit clk = 0, rst = 1; bit [7:0] d = 0; wire [7:0] q, y, t; wire big;
  dev dut(.clk(clk), .rst(rst), .d(d), .q(q), .y(y), .t(t), .big(big));
  always #5 clk = !clk;
  class reg_test extends uvm_test;
    `uvm_component_utils(reg_test)
    dev_block block; bit [63:0] state = 64'h9e3779b97f4a7c15;
    function new(string name, uvm_component parent); super.new(name, parent); endfunction
    function bit [63:0] next(); state ^= state << 13; state ^= state >> 7; state ^= state << 17; return state; endfunction
    function void build_phase(uvm_phase phase); block = dev_block::type_id::create("block"); block.build(); endfunction
    task run_phase(uvm_phase phase);
      uvm_status_e s; uvm_reg_data_t v, x; string names [$], name; uvm_reg r; int pick;
      phase.raise_objection(this);
      foreach (block.regs[k]) names.push_back(k);
      repeat (3) @(negedge clk);
      rst = 0;
      for (int k = 0; k < 400; k++) begin
        @(negedge clk) d = next();
        #(k % 3) v = next();
        if (k % 8 == 7) r = block.pair;
        else begin x = next(); pick = x % names.size(); name = names[pick]; r = block.regs[name]; end       // (Verilator: no calls in an index)
        v &= (64'd1 << r.get_n_bits()) - 1;
        if (r.get_name() != "pair") begin field_reg f; void'($cast(f, r)); v &= (64'd1 << f.value.get_n_bits()) - 1; end else v &= 'hffff;
        x = next();
        case (x % 5)
          0: r.poke(s, v);
          1: r.write(s, v, UVM_BACKDOOR);
          2: begin r.poke(s, v); r.mirror(s, UVM_CHECK, UVM_BACKDOOR); end
          3: r.mirror(s, UVM_CHECK, UVM_BACKDOOR);        // the chip has changed it: UVM_ERROR of UVM, with both
          4: begin r.set(v); r.update(s, UVM_BACKDOOR); end
        endcase
        r.peek(s, x);
        $display("REG %0t %s wrote %h %s peek %h mirrored %h", $time, r.get_name(), v, s.name(), x, r.get_mirrored_value());
        r.read(s, x, UVM_BACKDOOR);
        #1 $display("REG %0t read %h %s out %h %h %h %b", $time, x, s.name(), q, y, t, big);
        block.n.read(s, k % 4, x, UVM_BACKDOOR);
        $display("REG %0t memory %0d %h %s", $time, k % 4, x, s.name());
      end
      if ($test$plusargs("MEMORY")) for (int k = 0; k < 100; k++) begin
        @(negedge clk) d = next();
        v = next(); x = next();
        if (k % 2) block.n.poke(s, x % 4, v & 8'hff); else block.n.write(s, x % 4, v & 8'hff, UVM_BACKDOOR);
        $display("REG %0t memory %0d wrote %h %s", $time, x % 4, v & 8'hff, s.name());
        for (int i = 0; i < 4; i++) begin block.n.read(s, i, x, UVM_BACKDOOR); $display("REG %0t memory %0d %h %s", $time, i, x, s.name()); end
        @(posedge clk) #1 $display("REG %0t out %h %h %h %b", $time, q, y, t, big);
      end
      phase.drop_objection(this);
    endtask
  endclass
  initial run_test("reg_test");
endmodule
