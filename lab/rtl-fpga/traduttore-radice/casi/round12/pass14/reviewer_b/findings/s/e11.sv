module e11s(input [7:0] a, input tri1 en, output [7:0] y); assign y = en ? a : 8'h0; endmodule
module t_e11(input [7:0] a, output [7:0] y); e11s u(.a(a), .y(y)); endmodule
