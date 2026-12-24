module a10_sdiv_wide(input clk, input signed [79:0] a, input signed [79:0] b, output reg signed [79:0] q, output reg signed [79:0] r);
always @(posedge clk) begin q <= a / (b >>> 60); r <= a % (b >>> 50); end
endmodule
