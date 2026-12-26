// t - clk=2
module t(input clk, input [31:0] ad, input [31:0] b, output reg hit); reg [31:0] r; always @(posedge clk) begin r<=b; hit <= ad==r; end endmodule
