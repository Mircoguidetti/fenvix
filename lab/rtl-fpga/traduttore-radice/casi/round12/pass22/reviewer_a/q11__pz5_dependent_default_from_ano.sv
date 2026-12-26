// pz5 dependent default from another override
module sub #(parameter W = 4, parameter [W-1:0] M = '1)(input [15:0] a, output [15:0] o); assign o = a & M; endmodule
module t(input [15:0] a, output [15:0] g, h, g1, h1); sub #(.W(9)) u(a, g); assign h = a[8:0]; sub #(.W(3), .M(5'h1f)) v(a, g1); assign h1 = a[2:0]; endmodule
