module tb;
  logic clk = 0; logic [3:0] d = 9; logic [7:0] q;
  h4 dut(.clk(clk), .d(d), .q(q));
  initial begin #5 clk = 1; #1 $display("q %0d %0d", q, h4_pkg::f2(d)); $finish; end
endmodule
