module c #(parameter W = 8)(input [7:0] a, output [15:0] o); assign o = {W, a[3:0]}; endmodule
module t_e4(input clk, input [7:0] a, output [15:0] o); c #(.W(4'd8)) u(a, o); endmodule
