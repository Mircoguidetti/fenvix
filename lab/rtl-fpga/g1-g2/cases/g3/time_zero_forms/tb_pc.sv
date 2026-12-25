module tb; reg clk = 0, a = 1, b = 0; reg [1:0] sel = 1; wire [7:0] grant; wire ready; integer n;
  p_c dut(.*); always #5 clk = ~clk;
  always @(grant or ready) $display("%0t %h %b", $time, grant, ready);
  always @(posedge clk) $display("%0t edge %h %b", $time, grant, ready);
  always @(negedge clk) $display("%0t down %h %b", $time, grant, ready);
  initial begin for (n = 0; n < 60; n = n + 1) begin #3 a = n[0] | n[2]; sel = n; b = n % 5 == 0; end $finish; end
endmodule
