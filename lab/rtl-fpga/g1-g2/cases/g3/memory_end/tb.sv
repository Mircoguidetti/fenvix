module tb; reg clk = 0, we = 1; reg [3:0] at = 0; reg [7:0] d = 1; wire [7:0] now, other; integer n, seed = 3;
  m dut(.*); always #5 clk = ~clk;
  initial begin for (n = 0; n < 400; n = n + 1) begin #1 at = $random(seed); #1 d = $random(seed); we = n[2]; #1 $display("%h %b %h %h", at, we, now, other); end $finish; end
endmodule
