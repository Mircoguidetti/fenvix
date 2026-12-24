// a monitor bound into a sub-module of the chip
module mon(input clk, input [7:0] seen);
  always @(negedge clk) $display("mon: %m seen %0d", seen);
endmodule
module tb;
  reg clk = 0; reg [7:0] d = 1; wire [7:0] q;
  bs dut(.clk(clk), .d(d), .q(q));
  bind inc8 mon u_mon(.clk(clk), .seen(seen));
  always #5 clk = ~clk;
  always @(posedge clk) d <= d + 1;
  initial begin #42 $display("tb_bs: q %0d", q); $finish; end
endmodule
