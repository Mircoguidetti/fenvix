module m800200034(input clk, input [66:0] i0, input [95:0] i1, input [66:0] i2, input signed [7:0] i3, input signed [63:0] i4, output [66:0] o_c0a, output [7:0] o_c0b, output [31:0] o_c1a, output [63:0] o_c1b, output [31:0] o_c2a, output [31:0] o_c2b, output [63:0] o_r0, output [0:0] o_r1);
logic signed [66:0] c0a;
logic signed [7:0] c0b;
always_comb begin c0a = ({97'sh1, i3} - (95'sh7fffffffffffffffffffffff * i4)); c0b = ($unsigned(128'shffffffffffffffffffffffffffffffff) | (i1[62:49] || 95'h1)); if (i4) begin if ((67'h3ffffffffffffffff <= 1'h0)) begin c0a = (i1 != i3[1:1]); end c0a[(i3[0:0] * 21) -: 21] = {(i4[3:1] || i0), i2[50:15]}; end else begin if ((i1 ? 96'hffffffffffffffffffffffff : i4[30:9])) begin c0a = {($signed(i3[((1 - i3[0:0]) * 1 + 6) -: 4]) & (i0 ? i3 : i3[{i3[3:0], 2'd3} -: 4])), ((i3 >>> i4) || (i2 << i0[60:45]))}; c0a[(i3[3:0] * 8 + 8) -: 32] = (((^32'sh0) * i2) <<< i1); end else begin c0a = (i2 + (i0[((3 - i3[2:0]) * 4 + 2) +: 29] - i4)); c0b = ((i0 + (~|i2)) ? ((i4 + i1) * (i2 >> 4)) : (i0[56:20] >>> i2)); end case (4'(8'hff)) 4'd11: begin c0b = (i3[1:1] && i1); end 4'd8: begin c0b = (i4[23:1] + i0[(66 - i3[2:0] * 28) +: 28]); end 4'd0: begin c0b = ((!i0) >>> 10); end 4'd1: begin c0a[{i3[0:0], 2'd2} -: 12] = ({i1, i2} > 65'(i0[15:2])); end default: begin c0b = ({4{i4[60:30]}} - (i0 ~^ i1)); end endcase end end
logic signed [31:0] c1a;
logic signed [63:0] c1b;
always_comb begin c1a = 64'((|c0b[2:1])); c1b = ((|128'h5b23520fa4e23f2b832c478b6d33a8dc) * (i2 && i4[51:47])); c1a = (8'($unsigned(i0)) ? (~|(67'h3ffffffffffffffff | i3)) : (!(c0b[(7 - c0b[1:0] * 1) -: 2] == i1))); c1b = ((&(i0 <= 130'shac82ffa54938490e282da3c5cba2f0bf)) ? (128'(i4) - (i2[(66 - c0b[3:0] * 30) -: 30] <<< i0)) : (&(&130'sh1ffffffffffffffffffffffffffffffff))); end
logic signed [31:0] c2a;
logic [31:0] c2b;
always_comb begin c2a = ((^c1b) + (67'sh1 ? i1[(83 - i3[2:0]) -: 13] : 67'h1)); c2b = $unsigned((~|i1)); c2a = (i3 - i2[(c0b[3:0] - 2) -: 30]); end
logic [63:0] r0;
logic signed [0:0] r1;
logic [31:0] a0 [3];
always_ff @(posedge clk) begin r0 <= ((|i0[40:38]) & (8'(c2b) * (i0[42:32] - a0[r1]))); r0[{c0b[2:0], 3'd3} -: 26] <= ({i3, 97'h182cbb945fc3f765262a137f7} | $unsigned(a0[r1])); r0 <= $signed(r1); end
always_ff @(posedge clk) begin if ((i0[11:0] >> i2)) begin r1 <= (r0 | 64'sh8000000000000000); r1 <= (65'((128'h7e99ab8268d937da88fb0e962a9d3347 >>> 2)) ? (~(r1 ? r1 : r1)) : ({c2a, c0a} + $unsigned(i0[(i3[2:0] - 0) +: 27]))); end if ((|i0)) begin r1 <= (r1 != 130'h3ffffffffffffffffffffffffffffffff); end else begin r1 <= $unsigned(i4[46:2]); r1 <= $unsigned(a0[i3]); end end
assign o_c0a = c0a;
assign o_c0b = c0b;
assign o_c1a = c1a;
assign o_c1b = c1b;
assign o_c2a = c2a;
assign o_c2b = c2b;
assign o_r0 = r0;
assign o_r1 = r1;
endmodule
