module t(input clk, input [7:0] a, b, output [142:0] y); assign y = {95'h7fff_ffff_ffff_ffff_ffff_ffff, 1'b0, 31'h7fff_ffff, !(a>=b), 15'd0}; endmodule
