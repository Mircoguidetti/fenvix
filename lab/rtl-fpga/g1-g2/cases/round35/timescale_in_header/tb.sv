module tb;
  logic clk = 0; logic [7:0] d = 1; wire [7:0] q; wire done;
  chip dut(.clk(clk), .d(d), .q(q));
  bfm b(.done(done));
  always #5 clk = ~clk;
  initial begin #202 $display("t %0t q %0d done %0d", $time, q, done); $finish; end
endmodule
