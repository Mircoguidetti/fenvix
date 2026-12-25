module tb;
  logic clk = 0; logic [3:0] d = 5, q;
  rs dut(.clk(clk), .d(d), .q(q));
  always @(q) $display("%0t q %0d", $time, q);
  initial begin #5 clk = 1; #1 $display("q %0d", q); $finish; end
endmodule
