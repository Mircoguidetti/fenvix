module e12s(input [7:0] a, input en, output [7:0] y); pullup(en); assign y = en ? a : 8'h0; endmodule
module t_e12(input [7:0] a, output [7:0] y); e12s u(.a(a), .en(), .y(y)); endmodule
