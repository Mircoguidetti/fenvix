module m800400000(input clk, input [4:0] i0, input [31:0] i1, input [4:0] i2, input [3:0] i3, input signed [2:0] i4, output [63:0] o_c0a, output [127:0] o_c0b, output [63:0] o_c1a, output [63:0] o_c1b, output [127:0] o_r0, output [95:0] o_r1, output [127:0] o_r2);
logic [63:0] c0a;
logic signed [127:0] c0b;
always_comb begin c0a = {3{(i3[3:0] ? i1 : i1)}}; c0b = (5'h10 ^ (i2[4:4] >> 33)); c0a[(i4[0:0] * 4) -: 32] = ((i0 ^ i1[6:2]) | (i0 + i2[(4 - i2[3:0] * 8) +: 1])); end
logic [63:0] c1a;
logic [63:0] c1b;
always_comb begin c1a = {2{(c0a - c0a)}}; c1b = ({i0, 32'hf4c6d7df} >>> 16); c1a[(i2[1:0] * 4 + 28) +: 8] = $signed((i0[2:2] & i0[((0 - i2[0:0]) * 8 + 3) -: 1])); end
logic [127:0] r0;
logic [95:0] r1;
logic [127:0] r2;
logic [15:0] a0 [8];
always_ff @(posedge clk) begin r0[(i3[2:0] * 10) +: 10] <= {($signed(c1a) ~^ (a0[(7 - i3[1:0])] < r1)), ((r1 + r0[((2 - i2[3:0]) * 4 + 6) -: 18]) + (c0b != 16'h0))}; r0 <= ((-(32'h7fffffff <<< 7)) - ({a0[i3], c1b[(47 - i2[1:0]) -: 17]} ? {a0[(i2 + 1)], i0} : (i4 ^ r0))); if (a0[(7 - i2[1:0])]) begin r0 <= (-{c0a, i4}); r0 <= {4{8'(32'(4'sh1))}}; end else begin if ($signed(i1)) begin r0 <= (a0[0] ? 5'h0 : r1[43:15]); r0 <= ($unsigned((r1 <<< i0)) ~^ ((a0[i4] ? 4'h0 : r2) >>> 12)); end else begin r0 <= ((c0b[121:82] + (c0b[((3 - i2[2:0]) * 1 + 6) +: 10] * a0[1])) || r0); r0[(i2[0:0]) -: 35] <= (i2[0:0] & i0); end end if ((~r0[117:63])) begin a0[(7 - i3[1:0])][(i0[2:0] * 1) +: 3] <= r0[70:68]; if ((^c1b)) begin r0[((3 - i3[1:0]) * 1 + 3) -: 38] <= (((a0[i4] * i3) ? (-5'sh1f) : (a0[6] ~^ i1)) ~^ $unsigned((a0[(i0 + 3)] ? a0[(7 - i3[1:0])] : c0a))); r0[((128 - i0[3:0]) * 18) -: 18] <= {4'(c0b[40:8]), 16'(i3[{i4[2:0], 3'd1} +: 2])}; end end else begin if ({3{a0[i4 % 8]}}) begin a0[6] <= (i4 >= 32'ha); end else begin r0[(127 - i0[3:0] * 56) +: 56] <= (|({3{c1a}} || (i3 >>> 39))); r0[(127 - i4[2:0] * 1) +: 21] <= (((32'h0 - c0b) | (c1b ^ r2)) | r1); end r0[(69 - i3[0:0]) -: 59] <= ((~|r2) ? ((c0b ^ i3) + (i4 ? r1 : c1a)) : ((i0[((7 - i4[2:0]) * 2 + 1) +: 2] ? 16'sh8281 : i4) * 8'h7f)); end end
always_ff @(posedge clk) begin if ((i0 ~^ r1)) begin if ((~i0)) begin r1 <= $signed(r0); r1[(95 - i3[2:0] * 4) -: 40] <= ({4{4'hc}} - (!i1)); end end else begin r1 <= {i2[{i0[0:0], 2'd0} +: 1], c0a}; end r1 <= ($unsigned((r1 + i4)) < ((32'hdab13c6d - i0) > $signed(a0[(7 - i0[1:0])]))); case (4'(i3)) 4'd3: begin r1[(87 - i3[3:0]) -: 9] <= (32'h0 ? r1[(i3[1:0]) +: 29] : c0b[((6 - i3[1:0]) * 8 + 4) -: 39]); end 4'd9: begin r1[((56 - i0[0:0]) * 1) +: 40] <= i4; end 4'd15: begin r1 <= (i3 >> i2[0:0]); end 4'd14: begin r1[(69 - i3[1:0]) -: 27] <= (((5'sh14 - r2) >>> 27) + (&(r0 | i2[((2 - i3[3:0]) * 1 + 3) -: 2]))); end default: begin r1 <= {r1, (c1a ? r1 : i4)}; end endcase end
always_ff @(posedge clk) begin r2[((3 - i2[3:0]) * 1 + 7) -: 19] <= (r2 | i4); case (4'(5'h4)) 4'd12: begin r2 <= (^4'h9); end 4'd10: begin r2[((127 - i3[1:0]) * 1) -: 4] <= $signed(c1b); end 4'd1: begin r2 <= ({i0, (~|c1b)} - ((c1a[(i3[0:0]) -: 24] ? i1 : i3) >> c1b)); end default: begin r2[(i4[2:0] * 1 + 65) +: 57] <= (c1a >> 0); end endcase end
assign o_c0a = c0a;
assign o_c0b = c0b;
assign o_c1a = c1a;
assign o_c1b = c1b;
assign o_r0 = r0;
assign o_r1 = r1;
assign o_r2 = r2;
endmodule
