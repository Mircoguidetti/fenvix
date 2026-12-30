module j3(input clk, input [99:0] v, input [6:0] i, output [7:0] o, output p);
 assign o = v[i +: 8]; assign p = v[i];
endmodule
