module tb; reg clk = 0, rst_n = 0, v = 0, b = 0; wire rdy, w; integer n, c = 0, seed = 9;
  fs1 dut(.*); always #5 clk = ~clk; always @(rdy) if ($time > 0) c = c + 1;
  always @(posedge clk) begin $display("%0t edge %b %b", $time, rdy, w); rst_n <= $time > 20; {v, b} <= $random(seed); end
  initial begin for (n = 0; n < 100; n = n + 1) begin #3 $display("%0t %b %b", $time, rdy, w); end $display("changes %0d", c); $finish; end
endmodule
