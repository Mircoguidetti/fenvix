module tb; reg clk = 0, v = 1; reg [3:0] off = 0; wire r; integer n;
  d1 dut(.*); always #5 clk = ~clk;
  always @(r) $display("%0t r %b", $time, r);
  always @(posedge clk) $display("%0t edge %b", $time, r);
  initial begin for (n = 0; n < 60; n = n + 1) begin #3 v = n[0] | n[2]; off = n; end $finish; end
endmodule
