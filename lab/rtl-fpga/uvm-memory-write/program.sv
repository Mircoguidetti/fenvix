// Closing proof 2: a UVM test that writes a program in the memory of chips/soc.v by name (uvm_hdl_deposit and uvm_mem::poke), runs it and reads what it
// left in the memory; then the same with other numbers, one instruction and one datum written while the program runs. prova_program.py
// writes the programs and compares the lines that begin with RUN with the ones of the chip and with what Python computes.
`timescale 1ns/1ns
package soc_test;
  import uvm_pkg::*;
  class soc_block extends uvm_reg_block;
    `uvm_object_utils(soc_block)
    uvm_mem ram;
    function new(string name = "soc_block"); super.new(name, UVM_NO_COVERAGE); endfunction
    function void build();
      default_map = create_map("map", 0, 4, UVM_LITTLE_ENDIAN);
      ram = new("ram", 512, 32, "RW", UVM_NO_COVERAGE); ram.configure(this, "ram"); default_map.add_mem(ram, 0, "RW");
      add_hdl_path("tb.dut"); lock_model();
    endfunction
  endclass
endpackage
module tb;
  import uvm_pkg::*; import soc_test::*;
  bit clk = 0, resetn = 0; wire trap, out_valid; wire [31:0] out;
  soc dut(.clk(clk), .resetn(resetn), .trap(trap), .out(out), .out_valid(out_valid));
  always #5 clk = !clk;
  int cycle = 0;
  always @(negedge clk) begin cycle++; if (out_valid) $display("RUN %0d out %h", cycle, out); end
  class program_test extends uvm_test;
    `uvm_component_utils(program_test)
    soc_block block;
    function new(string name, uvm_component parent); super.new(name, parent); endfunction
    function void build_phase(uvm_phase phase); block = soc_block::type_id::create("block"); block.build(); endfunction
    task run_phase(uvm_phase phase);
      bit [31:0] words [512]; uvm_hdl_data_t v; uvm_status_e s; uvm_reg_data_t x; string file;
      phase.raise_objection(this);
      void'($value$plusargs("PROGRAM=%s", file));
      for (int part = 0; part < 2; part++) begin
        @(negedge clk) resetn = 0;
        repeat (3) @(negedge clk);
        foreach (words[i]) words[i] = 0;
        $readmemh($sformatf("%s%0d.hex", file, part), words);
        foreach (words[i])
          if (i % 2) begin block.ram.poke(s, i, words[i]); if (s != UVM_IS_OK) `uvm_error("PROGRAM", "poke") end
          else begin v = words[i]; if (!uvm_hdl_deposit($sformatf("tb.dut.ram[%0d]", i), v)) `uvm_error("PROGRAM", "deposit") end
        // the bench reads back what it wrote
        foreach (words[i]) begin v = 0; void'(uvm_hdl_read($sformatf("tb.dut.ram[%0d]", i), v)); if (v[31:0] !== words[i]) `uvm_error("PROGRAM", "read back") end
        @(negedge clk) resetn = 1;
        for (int k = 0; k < 40000 && !trap; k++) begin
          @(negedge clk);
          // half of a word: the immediate of `addi x5, x5, 0` in the loop; then a datum that the program reads at the end
          if (part == 1 && k == 700) begin v = 12'd3; void'(uvm_hdl_deposit("tb.dut.ram[8][31:20]", v)); end
          if (part == 1 && k == 900) block.ram.poke(s, 300, 32'h1234_5678);
        end
        $display("RUN %0d trap %b", cycle, trap);
        for (int i = 0; i < 512; i++) begin block.ram.peek(s, i, x); $display("RUN word %0d %h", i, x[31:0]); end
      end
      phase.drop_objection(this);
    endtask
  endclass
  initial run_test("program_test");
endmodule
