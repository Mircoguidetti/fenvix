module v15(input clk, input [31:0] i0, input [3:0] i3, input [1:0] i4, output [127:0] o);
logic signed [127:0] c1a;
assign o = c1a;
always_comb begin c1a = i0; c1a[(i4[1:0] * 8 + 11) -: 49] = ~49'(i3); end
endmodule
