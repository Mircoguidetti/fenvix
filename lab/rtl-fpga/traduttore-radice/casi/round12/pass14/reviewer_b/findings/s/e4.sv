`unconnected_drive pull1
module e4s(input [7:0] a, input [7:0] k, output [7:0] y); assign y = a ^ k; endmodule
module t_e4(input [7:0] a, output [7:0] y); e4s u(.a(a), .k(), .y(y)); endmodule
`nounconnected_drive
