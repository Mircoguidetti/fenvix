// the source and three stages one after the other: `ready` goes back through all of them in the same instant
module tb; reg clk = 0, rst = 1; reg take = 0; integer n = 0, sum = 0;
  wire v0, v1, v2, v3, r0, r1, r2; wire [7:0] d0, d1, d2, d3, sent;
  source s(.clk(clk), .rst(rst), .ready(r0), .valid(v0), .data(d0), .sent(sent));
  stage a(clk, rst, v0, d0, r0, v1, d1, r1), b(clk, rst, v1, d1, r1, v2, d2, r2);
  stage c(.clk(clk), .rst(rst), .in_valid(v2), .in_data(d2), .in_ready(r2), .out_valid(v3), .out_data(d3), .out_ready(take));
  always #5 clk = ~clk;
  always @(posedge clk) begin
    n <= n + 1; rst <= n < 2; take <= (n % 7) != 2 && (n % 11) < 8;
    if (v3 && take) begin sum <= sum * 31 + d3; $display("%0t got %h sum %h", $time, d3, sum); end
    if (n > 200) $finish;
  end
  always @(negedge clk) $display("%0t %b%b%b %b%b%b%b %h", $time, r0, r1, r2, v0, v1, v2, v3, sent);
  always @(r0) $display("%0t r0 %b", $time, r0);
endmodule
