import uvm_pkg::*;
class rg extends uvm_reg; `uvm_object_utils(rg) uvm_reg_field f;
 function new(string name="rg"); super.new(name,32,UVM_NO_COVERAGE); endfunction
 virtual function void build(); f=uvm_reg_field::type_id::create("f"); f.configure(this,32,0,"RW",0,0,1,1,1); endfunction endclass
class blk extends uvm_reg_block; `uvm_object_utils(blk) rg r;
 function new(string name="blk"); super.new(name,UVM_NO_COVERAGE); endfunction
 virtual function void build(); r=rg::type_id::create("r"); r.configure(this,null,""); r.build(); r.add_hdl_path_slice("r",0,32);
  default_map=create_map("m",0,4,UVM_LITTLE_ENDIAN); default_map.add_reg(r,0); add_hdl_path("dut"); lock_model(); endfunction endclass
class te extends uvm_test; `uvm_component_utils(te) function new(string n, uvm_component p); super.new(n,p); endfunction
 task run_phase(uvm_phase phase); blk b; uvm_status_e s; uvm_reg_data_t v; uvm_hdl_data_t w; phase.raise_objection(this);
  b=blk::type_id::create("b"); b.build();
  b.r.write(s,32'hcafe1234,UVM_BACKDOOR); $display("WRITE %s",s.name());
  b.r.read(s,v,UVM_BACKDOOR); $display("READ %s %h",s.name(),v);
  $display("RAW %0d %h, unknown %0d, force %0d", uvm_hdl_read("dut.r",w), w[31:0], uvm_hdl_read("dut.zz",w), uvm_hdl_force("dut.r",1));
  phase.drop_objection(this); endtask endclass
module t; initial run_test("te"); endmodule
