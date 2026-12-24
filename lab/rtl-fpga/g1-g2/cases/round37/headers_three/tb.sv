module tb;
  logic clk = 0; logic [7:0] d = 1, q;
  c dut(.clk(clk), .d(d), .q(q));
  always #5 clk = ~clk;
  always @(posedge clk) begin #1 $display("%0t q %0d", $time, q); d = d + 7; end
  initial #32 $finish;
endmodule
