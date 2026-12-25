module m800400014(input clk, input [31:0] i0, input [15:0] i1, input [15:0] i2, input [4:0] i3, input [4:0] i4, output [127:0] o_c0a, output [127:0] o_c1a, output [47:0] o_c1b, output [127:0] o_r0, output [31:0] o_r1, output [127:0] o_r2);
logic [127:0] c0a;
always_comb begin c0a = i0;  end
logic signed [127:0] c1a;
logic [47:0] c1b;
always_comb begin c1a = ((c0a[91:47] << 16) ~^ $signed(i3[(i4[0:0] - 2) -: 1])); c1b = {(32'h5bc58062 != 32'sh7fffffff), (i2[1:1] ? c0a[90:12] : c0a)}; case (4'(i1)) 4'd10: begin c1a[(123 - i4[3:0]) +: 5] = 4'sh7; end 4'd1: begin c1a = (i1 & 5'sh0); end default: begin c1b = $unsigned(((i0[(i3[1:0] - 2) +: 5] & c0a[105:16]) >> i2)); end endcase if ({2{i0}}) begin case (4'(i0)) 4'd6: begin c1b[(i3[0:0] * 11) -: 11] = (!(&16'h0)); end 4'd12: begin c1b = (16'he >= i0[((2 - i3[1:0]) * 8 + 0) -: 13]); end default: begin c1a[{i4[2:0], 2'd1} +: 9] = (^(i1 <= i3)); end endcase if ((i0[{i3[0:0], 2'd3} +: 4] - i2)) begin c1b = (c0a == i0[18:1]); c1b[((48 - i3[2:0]) * 4) +: 1] = (i0 >>> 0); end else begin c1b[{i3[2:0], 3'd3} +: 22] = {5'sh3, i3}; c1a[(i4[1:0] * 8 + 11) -: 49] = (c0a ~^ c0a[(i3[2:0] - 0) -: 37]); end end if ((|i0[25:9])) begin if ((c0a[(127 - i3[2:0] * 4) +: 19] | i2)) begin c1a[(i3[2:0] - 0) +: 9] = (i2 - ((i4 | c0a) - (i0[25:4] & i1[(i4[2:0] * 1 + 3) -: 6]))); c1b[((48 - i3[1:0]) * 4) +: 23] = (16'sh0 - 32'sh7fffffff); end end else begin c1a[(127 - i3[2:0] * 4) +: 45] = ((~|i0) * i4[(i3[0:0] * 1 + 1) +: 2]); c1a = (16'ha | i3); end end
logic signed [127:0] r0;
logic signed [31:0] r1;
logic [127:0] r2;
logic [4:0] a0 [4];
always_ff @(posedge clk) begin r2[{i3[1:0], 3'd2} -: 20] <= {{i4, c0a}, c0a}; r2 <= ((i3[(i4[0:0] * 8) +: 2] << i2[2:1]) && (r0[((3 - i3[2:0]) * 1) +: 19] ? c1a : c1b)); end
assign o_c0a = c0a;
assign o_c1a = c1a;
assign o_c1b = c1b;
assign o_r0 = r0;
assign o_r1 = r1;
assign o_r2 = r2;
endmodule
