module i #(parameter P = 1)(output [15:0] v, output [7:0] n, output l); assign v = {4'd1, P}; assign n = $bits(P); assign l = P < 0; endmodule
module t_upslc(input clk, input a, output [24:0] o); localparam [15:0] K = 16'h1234; i #(K[15:8]) x(o[15:0], o[23:16], o[24]); endmodule
