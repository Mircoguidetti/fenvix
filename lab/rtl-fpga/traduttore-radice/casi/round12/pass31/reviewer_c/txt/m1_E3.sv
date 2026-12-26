module c #(parameter logic [39:0] K = 0)(output [39:0] o); assign o = K; endmodule
module t(input clk, output [39:0] y); localparam int A0 = 9; c #(.K(1'b0 - $clog2(A0))) u(y); endmodule
