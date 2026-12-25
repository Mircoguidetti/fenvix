module tb; reg clk = 0; reg [3:0] in = 2; wire [3:0] y, q; integer n;
  g dut(.*); always #5 clk = ~clk;
  initial begin for (n = 0; n < 4; n = n + 1) begin #6 in = in + 3; if (n == 2) force dut.q = 4'd15; #1 $display("%0t y%h q%h", $time, y, q); if (n == 2) release dut.q; #3 $display("%0t y%h q%h", $time, y, q); end $finish; end
endmodule
