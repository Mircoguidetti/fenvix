module tb;
  logic clk = 0; logic [15:0] q, r;
  chip dut(.clk(clk), .q(q), .r(r));
  always #5 clk = ~clk;
  always @(posedge clk) #1 $display("%0t q %0d r %0d", $time, q, r);
  initial #42 $finish;
endmodule
