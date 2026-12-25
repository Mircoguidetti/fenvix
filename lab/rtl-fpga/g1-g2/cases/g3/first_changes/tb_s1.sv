module tb; reg clk = 0, en = 0; reg [7:0] r = 0; reg [1:0] s = 0; wire [2:0] y; wire v; wire [7:0] o; integer n, seed = 5, c = 0;
  s1 dut(.*); always #5 clk = ~clk; always @(v) if ($time > 0) c = c + 1; always @(posedge clk) begin $display("%0t edge %h %b %h", $time, y, v, o); r <= r >> 1; end
  initial begin for (n = 0; n < 100; n = n + 1) begin #2 $display("%0t %h %b %h", $time, y, v, o); #1 r = $random(seed); end $display("changes %0d", c); $finish; end
endmodule
