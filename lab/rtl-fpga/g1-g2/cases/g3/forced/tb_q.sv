module tb; reg clk = 0; reg [3:0] in = 2; wire [3:0] y, q, twice; integer n;
  f dut(.*); always #5 clk = ~clk;
  initial begin for (n = 0; n < 12; n = n + 1) begin #6 in = in + 3; if (n == 5) force dut.q = 4'd7; #4 $display("%h %h %h", y, q, twice); end $finish; end
endmodule
