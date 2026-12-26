module i #(parameter P = 1)(output [15:0] v, output [7:0] n, output l); assign v = {4'd1, P}; assign n = $bits(P); assign l = ~P == 0; endmodule
module t_vpcnd(input clk, input a, output [24:0] o); localparam logic A = 1; localparam int K = 5; i #(K ? A : A) x(o[15:0], o[23:16], o[24]); endmodule
