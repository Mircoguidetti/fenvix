module c #(parameter P = 8'hf0, Q = P << 4, R = P + 8'h20)(output [15:0] o, p, q); assign o = P; assign p = Q; assign q = R; endmodule
module t_lp3(input clk, input a, output [15:0] o, p, q, r, s, u); c x(o, p, q); c #(.P(4'hf)) y(r, s, u); endmodule
