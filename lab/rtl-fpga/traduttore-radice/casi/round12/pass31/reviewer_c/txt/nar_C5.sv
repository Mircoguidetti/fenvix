module c #(parameter logic [39:0] K = 0)(output [39:0] o); assign o = K; endmodule
module t(input clk, output [39:0] y); localparam logic A0 = 0; c #(.K(A0 - $bits(int))) u(y); endmodule
