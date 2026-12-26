module c #(parameter int P = 0)(output [31:0] o); assign o = P; endmodule
module t_nar5(input clk, input a, output [95:0] o); localparam [3:0] N = 9; c #(.P(N + 4'd8)) u0(o[31:0]); c #(.P(N * N)) u1(o[63:32]); c #(.P($clog2(N) + 1'b1)) u2(o[95:64]); endmodule
