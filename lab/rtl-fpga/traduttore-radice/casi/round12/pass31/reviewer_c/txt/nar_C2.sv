interface c #(parameter logic [69:0] K = 0); endinterface
module t(input clk, output [69:0] y); localparam logic [69:0] A0 = 70'h200000000000000000; c #(.K((&A0) - $clog2(A0))) u(); assign y = u.K; endmodule
