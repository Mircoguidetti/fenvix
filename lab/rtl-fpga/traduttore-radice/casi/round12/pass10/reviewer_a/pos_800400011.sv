module m800400011(input clk, input [2:0] i0, input [4:0] i1, input [4:0] i2, input signed [15:0] i3, input [15:0] i4, output [47:0] o_c0a, output [127:0] o_c0b, output [47:0] o_r0, output [95:0] o_r1);
logic [47:0] c0a;
logic signed [127:0] c0b;
always_comb begin c0a = 32'((16'sh1 <<< 9)); c0b = {{i3[(i2[3:0] - 1) +: 3], i1}, (i4 >>> 24)}; if ({3{i4}}) begin c0b[(i1[2:0]) -: 63] = (((i3 ? i1 : i0) | 32'(i2[(i2[2:0] - 3) +: 1])) >> 17); end else begin c0a = ({4{i0}} + (i0 ? i4 : i4)); end c0b[(i2[2:0] - 0) +: 16] = (((i4[(i2[1:0] * 8 + 4) +: 6] && 4'shf) ? (|i4) : (i1 ? i1 : i2[(i1[2:0] * 8) -: 2])) ? ($unsigned(32'sh80000000) || 16'(i2)) : i0); end
logic [47:0] r0;
logic [95:0] r1;
logic [15:0] a0 [4];
always_ff @(posedge clk) begin if ((!16'sh1)) begin if (c0b) begin r0 <= (4'((i0 + i2)) == 16'((c0b ? i4 : i3))); r0[(47 - i2[1:0] * 4) -: 11] <= (~{r0[(i2[3:0] * 1) +: 9], i2}); end else begin r0[{i2[0:0], 2'd0} +: 19] <= (32'hffffffff >= c0b[77:75]); r0[(i2[2:0]) -: 20] <= i3; end end if ((8'sh4d * c0a)) begin r1[{i1[1:0], 2'd1} +: 14] <= ((i0 ? i0 : c0b[19:13]) <= (a0[(3 - i2[1:0])] + c0a[38:30])); end else begin r1[(91 - i0[1:0]) +: 5] <= $signed(i1[{i1[3:0], 3'd1} +: 2]); if ((i0 ? c0b : r1)) begin a0[i2 % 4][(15 - i1[1:0] * 4) +: 4] <= (5'sh8 ^ c0b); end else begin r1[((23 - i0[0:0]) * 4) +: 27] <= ((r0 + i4) ? {4{i0}} : (i4 + i2[2:0])); end end end
assign o_c0a = c0a;
assign o_c0b = c0b;
assign o_r0 = r0;
assign o_r1 = r1;
endmodule
