module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
reg [3:0] r=0; always @(posedge clk) r <= r + b; always @(posedge r) q <= q + 1;
endmodule
