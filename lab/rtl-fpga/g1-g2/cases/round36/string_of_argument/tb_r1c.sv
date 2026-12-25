module tb;
  logic clk = 0, q;
  r1c dut(.clk(clk), .q(q));
  initial begin #5 clk = 1; #1 $display("q %b", q); $finish; end
endmodule
