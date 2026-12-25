module e3s(input [7:0] a, input logic [7:0] k = 8'h11, output [7:0] y); assign y = a ^ k; endmodule
module t_e3(input [7:0] a, output [7:0] y); e3s u(.a(a), .y(y)); endmodule
