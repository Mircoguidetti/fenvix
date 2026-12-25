module tb; reg clk = 0; reg [3:0] req = 5; wire [3:0] gnt, mask_n; wire [1:0] idx; wire idle, one; integer n, c = 0;
  a5 dut(.*); always #5 clk = ~clk; always @(idle) c = c + 1;
  always @(posedge clk) begin $display("%0t edge %b %b %b %b %b %0d", $time, gnt, idx, idle, mask_n, one, c); if (n > 20) req <= req * 3 + 1; end
  initial begin for (n = 0; n < 60; n = n + 1) begin #3 req = n[2] ? 0 : n * 5; #1 $display("%0t %b %b %b %b %0d", $time, gnt, idx, idle, mask_n, c); end $finish; end
endmodule
