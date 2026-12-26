module c #(parameter logic [39:0] K = 0)(output [39:0] o); assign o = K; endmodule
module t(input clk, output [39:0] y); logic [3:0] q; c #(.K($size(q) - 32'd5)) u(y); endmodule
