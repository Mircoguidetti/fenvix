module tb;
  logic clk = 0; logic [15:0] q, r;
  c1 u1(.clk(clk), .q(q));
  c2 u2(.clk(clk), .q(r));
  always #5 clk = ~clk;
  always @(posedge clk) #1 $display("%0t q %h r %h", $time, q, r);
  initial #22 $finish;
endmodule
