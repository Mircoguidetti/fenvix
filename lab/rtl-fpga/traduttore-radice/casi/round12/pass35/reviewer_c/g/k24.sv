module m(input real r, output [3:0] y); assign y = 4'(int'(r)); endmodule
module t(input clk, input [3:0] a, output logic [3:0] y); m u(1.0, y); endmodule
