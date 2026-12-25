module tb; reg clk = 0, en = 0, d = 0; wire y; integer n; pullup(y); bufo dut(.*); always #5 clk = ~clk;
 initial begin for (n = 0; n < 4; n = n + 1) begin #10 en = n[0]; #1 $display("%0t en%b y%b", $time, en, y); end $finish; end endmodule
