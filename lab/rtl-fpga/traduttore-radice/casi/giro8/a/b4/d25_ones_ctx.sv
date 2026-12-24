module d25_ones_ctx(input clk, input a, input [7:0] c, input [39:0] d, output reg [7:0] q, output reg [39:0] r, output reg s); always @(posedge clk) begin q <= a ? '1 : c; r <= d + '1; s <= (d[7:0] == '1) | (c != '0); end
endmodule
