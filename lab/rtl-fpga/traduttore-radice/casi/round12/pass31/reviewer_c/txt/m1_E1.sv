module c #(parameter logic [39:0] K = 0)(output [39:0] o); assign o = K; endmodule
module t(input clk, output [39:0] y); localparam logic signed [7:0] A0 = -128; c #(.K((&A0) - $clog2(A0))) u(y); endmodule
