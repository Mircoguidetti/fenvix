module c #(parameter logic [69:0] K = 0)(output [69:0] o); assign o = K; endmodule
module t(input clk, output [69:0] y); localparam logic [69:0] A0 = 70'h200000000000000000; c #(.K((&A0) - $clog2(A0))) u(y); endmodule
