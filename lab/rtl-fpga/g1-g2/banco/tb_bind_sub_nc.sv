// a monitor bound with no connections into a chip sub-module, printing its path
module mon3; initial $display("mon3 %m"); endmodule
module tb;
  reg clk = 0; reg [7:0] d = 1; wire [7:0] q;
  bs dut(.clk(clk), .d(d), .q(q));
  bind inc8 mon3 u_mon();
  always #5 clk = ~clk;
  always @(posedge clk) d <= d + 1;
  initial begin #42 $display("tb_bs: q %0d", q); $finish; end
endmodule
