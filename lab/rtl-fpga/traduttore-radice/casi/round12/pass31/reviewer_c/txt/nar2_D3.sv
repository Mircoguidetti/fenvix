module c #(parameter logic [69:0] K = 0)(output o); assign o = K[46]; endmodule
module t(input clk, output y); localparam logic [69:0] A0 = 70'h200000000000000000; c #(.K((&A0) - $clog2(A0))) u(y); endmodule
