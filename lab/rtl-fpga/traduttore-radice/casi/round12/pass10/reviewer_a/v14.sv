module m800400014(input clk, input [31:0] i0, input [15:0] i1, input [15:0] i2, input [4:0] i3, input [4:0] i4, output [127:0] o_c0a, output [127:0] o_c1a, output [47:0] o_c1b, output [127:0] o_r0, output [31:0] o_r1, output [127:0] o_r2);
logic [127:0] c0a;
always_comb begin c0a = i0;  end
logic signed [127:0] c1a;
logic [47:0] c1b;
always_comb begin c1a = ((c0a[91:47] << 16) ~^ $signed(i3[(i4[0:0] - 2) -: 1])); c1b = {(32'h5bc58062 != 32'sh7fffffff), (i2[1:1] ? c0a[90:12] : c0a)};   if ({2{i0}}) begin   if ((i0[{i3[0:0], 2'd3} +: 4] - i2)) begin c1b = (c0a == i0[18:1]); c1b[((48 - i3[2:0]) * 4) +: 1] = (i0 >>> 0); end else begin c1b[{i3[2:0], 3'd3} +: 22] = {5'sh3, i3}; c1a[(i4[1:0] * 8 + 11) -: 49] = (c0a ~^ c0a[(i3[2:0] - 0) -: 37]); end end if ((|i0[25:9])) begin end else begin c1a[(127 - i3[2:0] * 4) +: 45] = ((~|i0) * i4[(i3[0:0] * 1 + 1) +: 2]); c1a = (16'ha | i3); end end
logic signed [127:0] r0;
logic signed [31:0] r1;
logic [127:0] r2;
logic [4:0] a0 [4];
assign o_c0a = c0a;
assign o_c1a = c1a;
assign o_c1b = c1b;
assign o_r0 = r0;
assign o_r1 = r1;
assign o_r2 = r2;
endmodule
