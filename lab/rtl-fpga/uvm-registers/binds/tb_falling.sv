// A register written at the falling edge, then nothing until the rising one (+GAP=0), or one more time unit (+GAP=1). The
// assertions bound to the ports and a clocking block look at the outputs at the rising edge.
`timescale 1ns/1ns
module looks(input clk, input rst, input [7:0] q, input [7:0] y, input even);
  small_q: assert property (@(posedge clk) disable iff (rst) q < 8'h40) else $display("%0t q is large", $time);
  is_even: assert property (@(posedge clk) disable iff (rst) even || q == 8'h01) else $display("%0t odd", $time);
endmodule
module tb; import uvm_pkg::*;
  reg clk = 0, rst = 1; reg [7:0] d = 0; wire [7:0] q, y; wire even; integer gap = 0, k; uvm_hdl_data_t v;
  chip dut(clk, rst, d, q, y, even);
  bind chip looks one(.clk(clk), .rst(rst), .q(q), .y(y), .even(even));
  clocking cb @(posedge clk); input q, even; endclocking
  always @(cb) $display("%0t clocking q %h even %b", $time, cb.q, cb.even);
  always #5 clk = ~clk;
  initial begin
    void'($value$plusargs("GAP=%d", gap));
    #42 rst = 0;
    for (k = 0; k < 8; k = k + 1) begin
      repeat (2) @(negedge clk);
      v = k % 2 ? 8'h03 : 8'h97;
      if (uvm_hdl_deposit("tb.dut.q", v) != 1) $display("not written");
      if (gap) #(gap);
    end
    #20 $display("end %0d", errors); $finish;
  end
endmodule
