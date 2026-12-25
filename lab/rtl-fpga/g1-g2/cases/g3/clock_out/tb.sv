module tb; reg clk = 0, en = 1; wire tick; wire [2:0] left; wire [7:0] q, y; integer n;
  div d(.clk(clk), .en(en), .tick(tick), .left(left)); cnt c(.clk(tick), .left(left), .q(q), .y(y));
  always #5 clk = ~clk;
  initial begin for (n = 0; n < 200; n = n + 1) begin #3 en = (n % 9) != 4; #4 $display("%0t %b %h %h %h", $time, tick, left, q, y); end $finish; end
  always @(posedge tick) $display("%0t tick, left %0d", $time, left);
endmodule
