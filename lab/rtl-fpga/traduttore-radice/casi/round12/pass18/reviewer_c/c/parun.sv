module m #(parameter P = 8'hff)(output [15:0] o, output [15:0] p); localparam X = 4'd15 + 4'd1; localparam Y = -P; assign o = P + 1; assign p = X + Y; endmodule
module t(input clk, input [3:0] a, output [15:0] o, p, q, r); m x(o,p); m #(.P(4'd9)) z(q,r); endmodule
