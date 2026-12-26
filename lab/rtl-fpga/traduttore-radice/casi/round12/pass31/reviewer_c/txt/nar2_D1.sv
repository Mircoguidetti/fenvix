module c #(parameter logic [69:0] K = 0)(output [69:0] o); assign o = K; endmodule
module t(input clk, output [69:0] y); localparam logic signed [69:0] A0 = 70'sd590295810358705651712; c #(.K((&A0) - $clog2(A0))) u(y); endmodule
