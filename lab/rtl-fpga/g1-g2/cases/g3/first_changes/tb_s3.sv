module tb; reg clk = 0, en = 0; reg [7:0] r = 5; reg [1:0] s = 0; wire [3:0] g; integer n, seed = 5, c = 0;
  s3 dut(.*); always #5 clk = ~clk; always @(g) if ($time > 0) c = c + 1; always @(posedge clk) begin $display("%0t edge %h", $time, g); r <= r >> 1; end
  initial begin for (n = 0; n < 100; n = n + 1) begin #2 $display("%0t %h", $time, g); #1 r = $random(seed); end $display("changes %0d", c); $finish; end
endmodule
