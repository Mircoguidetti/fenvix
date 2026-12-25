module m800200076(input clk, input [4:0] i0, input [96:0] i1, input signed [129:0] i2, input [129:0] i3, output [64:0] o_c0a, output [63:0] o_c1a, output [95:0] o_c1b, output [96:0] o_r0);
logic signed [64:0] c0a;
always_comb begin c0a = ((!i2[95:13]) & (i3 <<< i0)); c0a[(64 - i0[0:0] * 20) -: 20] = (i2[113:49] ? i1 : i0); end
logic [63:0] c1a;
logic [95:0] c1b;
always_comb begin c1a = (i2[((4 - i0[1:0]) * 8 + 2) -: 27] >> 29); c1b = ((i2 == i3[11:9]) & (c0a - i0)); c1a[(63 - i0[1:0] * 4) -: 22] = (i0[(i0[2:0]) +: 2] ? i2 : 130'h6); if ((i0[4:3] - i1[(i0[2:0] * 8 + 62) +: 26])) begin c1b = (i1 || 97'h9292c46863b9722dc13d4a14); end else begin c1b = i1; end end
logic signed [96:0] r0;
always_ff @(posedge clk) begin if ((c1b * c0a[(i0[2:0]) +: 3])) begin if ((^i0[(i0[2:0]) +: 1])) begin r0 <= c1b; end if ((c1a[4:3] ? 97'h8da93b5453d739209a451c8 : i3)) begin r0[((1 - i0[0:0]) * 8 + 1) +: 16] <= i3; r0[{i0[2:0], 3'd2} -: 13] <= ((i2[(i0[0:0] * 21 + 48) -: 21] && c0a) ? (i1[85:12] + c1b) : (r0[(79 - i0[3:0]) +: 18] + r0)); end end case (4'(i3)) 4'd9: begin r0 <= (i3 ^ (i1[18:13] ? i1 : i3[90:12])); end 4'd13: begin r0[(i0[1:0]) +: 27] <= (i3 << 32'h1); end 4'd11: begin r0 <= {c1b, 8'hb3}; end 4'd5: begin r0[((4 - i0[0:0]) * 1 + 2) -: 6] <= (r0 <= c1a[((2 - i0[3:0]) * 1 + 3) +: 24]); end default: begin r0[(88 - i0[2:0]) +: 9] <= ({4{96'sh3}} & (33'shffffffff || c1b)); end endcase r0 <= (((c1a[21:10] >> 22) ? c1b : (i3 ? i1 : i3[(i0[3:0]) -: 14])) ? 97'((c1a[61:54] ? c0a : r0[(82 - i0[2:0]) +: 15])) : (67'h277d8dc4d17d44060 + (c0a == c0a))); if (i1[51:28]) begin case (4'(c1a)) 4'd12: begin r0 <= ((i1 & c1b) * 8'(130'h1)); end 4'd15: begin r0 <= i0[0:0]; end 4'd8: begin r0 <= {c0a, r0}; end default: begin r0 <= (i1 + c1a); end endcase end else begin if ({4{i0[4:2]}}) begin r0 <= i1; r0 <= (i1[{i0[1:0], 2'd2} -: 1] - 97'h1ab9c5e3d71ab7fe1a559e729); end else begin r0[(i0[2:0] * 1) +: 7] <= (97'sh7f4239de7eee62cb97c652b ~^ c0a[26:10]); end end end
assign o_c0a = c0a;
assign o_c1a = c1a;
assign o_c1b = c1b;
assign o_r0 = r0;
endmodule
