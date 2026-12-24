module t04_negb(input clk, input clkb, input [3:0] a, output reg [3:0] q, r); always @(negedge clkb) q <= a; always @(posedge clk) r <= q + r; endmodule
