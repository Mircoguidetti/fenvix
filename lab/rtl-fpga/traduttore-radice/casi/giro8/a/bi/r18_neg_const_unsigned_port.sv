module c(input [7:0] a, input signed [7:0] b, output [15:0] y); assign y = a * 2 + b; endmodule
module r18_neg_const_unsigned_port(input clk, input [3:0] k, output reg [15:0] q); wire [15:0] y, z; c u(-3, -3, y); c v(.a(k - 4'd9), .b(k - 4'd9), .y(z)); always @(posedge clk) q <= y ^ z; endmodule
