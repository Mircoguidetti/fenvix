module tb; reg clk = 0, e = 0; reg [3:0] a = 0; wire [3:0] q; wire y; integer n;
  z1 dut(.*); always #5 clk = ~clk;
  initial begin for (n = 0; n < 60; n = n + 1) begin #1 a = n * 7; e = n[1]; #3 $display("%h %b", q, y); end $finish; end
endmodule
