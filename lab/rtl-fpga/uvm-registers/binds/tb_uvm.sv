// a UVM bench with its binds in the same file
module on_ports(input clk, input [7:0] x); import uvm_pkg::*;
  kept: assert property (@(posedge clk) x != 8'h12) else `uvm_error("KEPT", "12")
endmodule
class packet; rand int n; rand bit [3:0] m; constraint few {n > 0; n < 5;} endclass       // only the bind that goes uses it
module on_register(input clk, input [7:0] x); import uvm_pkg::*;
  gone: assert property (@(posedge clk) x != 8'h12) else `uvm_error("GONE", "12")
  packet p = new;
  initial begin uvm_config_db#(shortint)::set(null, "*", "k", 1); if (p.randomize() with {m == 2;} == 0) `uvm_error("GONE", "random") end
endmodule
bind chip on_ports p(.clk(clk), .x(q));
bind chip on_register r(.clk(clk), .x(a));
package env; import uvm_pkg::*;
  class item extends uvm_sequence_item; rand int size; function new(string n = ""); super.new(n); endfunction endclass
  class test extends uvm_test; `uvm_component_utils(test)
    function new(string n, uvm_component parent); super.new(n, parent); endfunction
    task run_phase(uvm_phase phase); item i = new; phase.raise_objection(this); if (i.randomize() with {size > 2;} == 0) `uvm_error("T", "random") #50 `uvm_info("T", "hello", UVM_LOW) phase.drop_objection(this); endtask
  endclass
endpackage
module tb; import uvm_pkg::*; reg clk = 0, rst = 1; reg [7:0] d = 0; wire [7:0] q, y; wire even;
  chip dut(clk, rst, d, q, y, even); always #5 clk = ~clk; initial run_test("env::test");
endmodule
