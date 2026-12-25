module os_dly_assign(input clk, input [7:0] a, output [7:0] q); assign #2 q = a ^ 8'h55; endmodule
