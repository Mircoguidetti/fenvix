module m(input c, input [3:0] a, output logic [3:0] y); always @(posedge c) y <= a; endmodule
module t(input clk, input [3:0] a, output [3:0] y, z); m u(.c(~clk), .a(a), .y(y)); m v(.c(clk), .a(y), .y(z)); endmodule
