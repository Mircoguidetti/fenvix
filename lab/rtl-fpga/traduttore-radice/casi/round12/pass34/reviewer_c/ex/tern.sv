module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
assign w = en ? 4'sd3 - 4'sd5 : a - b; always @(posedge clk) q <= en ? $signed(a) : $signed(b);
endmodule
