// a monitor bound into the chip that watches an internal signal (common verification pattern)
module mon(input clk, input [7:0] cnt);
  always @(negedge clk) $display("mon: %m cnt %0d", cnt);
endmodule
module tb;
  reg clk = 0; reg [7:0] d = 1; wire [7:0] q;
  bd dut(.clk(clk), .d(d), .q(q));
  bind bd mon u_mon(.clk(clk), .cnt(cnt));
  always #5 clk = ~clk;
  initial begin #42 $display("tb_bd: q %0d", q); $finish; end
endmodule
