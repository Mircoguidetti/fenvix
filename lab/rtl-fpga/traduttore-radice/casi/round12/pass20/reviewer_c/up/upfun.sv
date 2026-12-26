module i #(parameter P = 1)(output [15:0] v, output [7:0] n, output l); assign v = {4'd1, P}; assign n = $bits(P); assign l = P < 0; endmodule
module t_upfun(input clk, input a, output [24:0] o); function automatic [7:0] f(input int x); return x; endfunction i #(f(18)) x(o[15:0], o[23:16], o[24]); endmodule
