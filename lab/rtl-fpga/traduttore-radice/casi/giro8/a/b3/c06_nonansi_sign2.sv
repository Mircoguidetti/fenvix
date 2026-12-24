module c(a, y); input [3:0] a; output [3:0] y; reg signed [3:0] y; always @* y = a; endmodule
module c06_nonansi_sign2(input clk, input [3:0] a, output reg [7:0] q); wire signed [3:0] y; c u(a, y); always @(posedge clk) q <= y + 8'sd1;
endmodule
