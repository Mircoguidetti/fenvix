module tb;
  logic clk = 0; logic [7:0] d = 1; wire [7:0] q1, q2;
  c1 u1(.clk(clk), .d(d), .q(q1));
  c2 u2(.clk(clk), .d(d), .q(q2));
  always #5 clk = ~clk;
  initial begin #42 $display("q %0d %0d", q1, q2); $finish; end
endmodule
