module v16(input clk, input [31:0] i0, input [4:0] i3, input [1:0] i4, output [127:0] o, output [127:0] q);
logic [127:0] c1a, c1b;
assign o = c1a; assign q = c1b;
always_comb begin c1a = i0; c1b = i0; if (i0[0]) c1b[((48 - i3[2:0]) * 4) +: 1] = i0[1]; if (i0[2]) c1b[(127 - i3) +: 45] = 5; end
endmodule
