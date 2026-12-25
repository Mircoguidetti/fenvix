module m800200030(input clk, input [1:0] i0, input signed [0:0] i1, input [129:0] i2, input [64:0] i3, input [7:0] i4, output [31:0] o_c0a, output [96:0] o_r0, output [64:0] o_r1, output [0:0] o_r2);
logic [31:0] c0a;
always_comb begin c0a = ((i2[37:25] ^ i2) == (i1 > i1)); if (i4) begin if ((i3[5:4] - 64'sh7fffffffffffffff)) begin c0a = 97'h19ebaa4b64b80184e9d56afe1; end if ((i0 <= i2)) begin c0a = 1'(i2); end else begin c0a = (((i1 ^ i4) <<< i2[7:1]) - ((i3 >= i4) <<< 13)); c0a[(31 - i4[1:0] * 8) +: 7] = (((i2 + i4) > (i3 + i0)) <= (|$signed(i0))); end end c0a = ((i3[51:30] != i2) < (!i4[7:7])); c0a = $signed((i1 ^ i3)); end
logic signed [96:0] r0;
logic signed [64:0] r1;
logic [0:0] r2;
always_ff @(posedge clk) begin r0 <= ((|(r0 - i0)) ? ($signed(i2) || i2[{i1[0:0], 3'd1} -: 39]) : $signed(r0)); if ((i1 & i1)) begin r0 <= (|((r2 - i0) != (i2[114:81] & 67'h3ffffffffffffffff))); if ((r1 ~^ r1)) begin r0[((2 - i0[1:0]) * 2 + 1) +: 2] <= $unsigned((i2 && r0)); end end else begin if ((r1 - i0)) begin r0 <= r1; r0 <= 128'(c0a); end else begin r0[(r2[0:0] * 1 + 16) -: 23] <= $signed((r1[((6 - r2[0:0]) * 1 + 1) +: 23] >> i2[111:24])); r0 <= {i3, r2}; end end if ((i3 < i3)) begin if ((r2 <<< 9)) begin r0 <= r1; end else begin r0 <= {1{(~|i3[0:0])}}; r0[(i0[1:0] - 3) -: 48] <= ($unsigned(i0) ? (^r0) : (95'sh6b7c05086edba813e00977a8 + r1[56:11])); end end case (1'(i1)) 1'd1: begin r0 <= i4[2:2]; end 1'd0: begin r0 <= (i3[(64 - i0[1:0] * 4) +: 18] << 8); end default: begin r0[(96 - i4[1:0] * 8) +: 32] <= 32'(((i1 | r0[56:32]) >> 9)); end endcase end
always_ff @(posedge clk) begin if ((^r1)) begin if ((i3 & r2)) begin r1 <= (r2 ? i4 : i3); end else begin r1[{i0[1:0], 2'd1} -: 26] <= ((~8'(r1)) + ((|95'h7fffffffffffffffffffffff) != (i4 * i2))); r1 <= (r1[24:17] & i4[0:0]); end if ({r1, r0}) begin r1[(41 - i0[0:0]) +: 24] <= c0a; end else begin r1 <= (i3 ? 65'shffffffffffffffff : i1); r1 <= i0; end end else begin r1 <= ((r1 | (i3 ^ i0)) ? ((r2 ^ c0a[23:7]) ^ (i4 * r0)) : {r2, (67'sh79e3498966601628c ? i4 : i2)}); if ((r2 + i2)) begin r1 <= i1; r1 <= {r2, 33'h18b766b13}; end else begin r1[(i4[2:0] - 3) +: 26] <= ((!(r0[52:41] + r1[14:12])) ? ((i0 + 65'sh144d24ff607c46d14) ? (c0a + r2) : (i1 ? i1 : i3)) : (-c0a)); r1 <= (|i2); end end r1[(64 - i4[2:0]) +: 1] <= {({3{r2}} ? (r2 <<< i1) : (r0 ~^ i4)), ({i4[(i4[0:0] * 4) -: 1], r2} - {3{r2}})}; end
always_ff @(posedge clk) begin r2 <= $signed((r1 * c0a[7:3])); r2 <= ((32'sh0 + i1) <<< 7); r2 <= $signed(c0a); end
assign o_c0a = c0a;
assign o_r0 = r0;
assign o_r1 = r1;
assign o_r2 = r2;
endmodule
