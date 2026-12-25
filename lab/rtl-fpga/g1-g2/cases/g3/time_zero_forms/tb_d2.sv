module tb; reg clk = 0, v = 1; reg [15:0] d = 5; wire [71:0] wide; integer n;
  d2 dut(.*); always #5 clk = ~clk;
  always @(wide) $display("%0t wide %h", $time, wide);
  always @(posedge clk) $display("%0t edge %h", $time, wide);
  always @(negedge clk) $display("%0t down %h", $time, wide);
  initial begin for (n = 0; n < 60; n = n + 1) begin #3 v = n[0] | n[2]; d = d * 5 + 3; end $finish; end
endmodule
