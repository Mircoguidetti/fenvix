module a09_div_wide(input clk, input [127:0] a, input [127:0] b, output reg [127:0] q, output reg [127:0] r);
always @(posedge clk) begin q <= a / b; r <= a % b; end
endmodule
