module tb;
  logic clk = 0; logic [7:0] d = 40, q;
  hh dut(.clk(clk), .d(d), .q(q));
  initial begin #5 clk = 1; #1 $display("q %0d", q); $finish; end
endmodule
