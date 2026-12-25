module m800400009(input clk, input [7:0] i0, input signed [1:0] i1, input [3:0] i2, input [3:0] i3, output [127:0] o_c0a, output [47:0] o_c0b, output [95:0] o_r0, output [127:0] o_r1, output [31:0] o_r2);
logic signed [127:0] c0a;
logic signed [47:0] c0b;
always_comb begin c0a = {i2, {3{32'h3}}}; c0b = ((i1 - 32'shffffffff) != 8'(i0)); c0b[(i3[1:0] * 4 + 24) +: 5] = (-i2); end
logic [95:0] r0;
logic [127:0] r1;
logic [31:0] r2;
always_ff @(posedge clk) begin r0 <= {r0, {c0a[72:26], (c0a[4:3] <<< i3[(i2[3:0] * 1 + 1) +: 2])}}; if ((c0a ? i2 : i2)) begin if ((4'h1 <= i2[(3 - i0[3:0] * 8) -: 1])) begin r0[(86 - i2[0:0]) +: 10] <= c0b; end if ((c0a >> 17)) begin r0[(i1[1:0] - 3) -: 34] <= (32'h1 ? 4'sh6 : r0); r0 <= {{i0, 8'(r0)}, ({i0[(i1[1:0] * 1 + 1) -: 1], c0b[24:3]} & (i2 * i0))}; end else begin r0 <= (~|(~(!i0[3:3]))); r0[{i2[1:0], 3'd2} +: 9] <= (4'h0 * (i0 < 4'she)); end end else begin r0[{i1[0:0], 2'd1} +: 33] <= {c0a, c0a}; r0[(i1[1:0]) -: 31] <= (8'(i1) & i1); end end
always_ff @(posedge clk) begin if ((i1 - r1)) begin if ((i1 << 10)) begin r1 <= i0[(i1[1:0] - 3) -: 1]; r1[(i1[0:0] - 3) -: 14] <= r0; end else begin r1 <= (i3 ? ({4{r2}} ? {4{i3}} : (c0a[119:24] ^ r2)) : ((r2[28:5] * r2[12:9]) >> 8'h7f)); r1[(i3[3:0] * 4) +: 6] <= (((i3 ? c0b[44:18] : c0a) & (i2[2:1] + 16'h1213)) ? {$signed(i2[2:1]), (i3 ? r2 : c0b)} : ((i3 + c0a[(i3[0:0] * 60 + 32) +: 60]) < {r1[(107 - i3[2:0]) -: 21], i0})); end if ((i1 >= c0a)) begin r1 <= i3; r1 <= ({r0, i2} == $signed(c0a)); end end else begin r1[(i3[2:0] - 3) -: 54] <= (!4'h1); case (4'(i0)) 4'd15: begin r1 <= 16'(c0b); end 4'd5: begin r1[(101 - i2[0:0]) +: 27] <= (~(i2 * r1[112:78])); end 4'd9: begin r1[(i3[1:0]) -: 36] <= (-r0[19:14]); end 4'd1: begin r1[(i3[0:0] * 8 + 67) -: 29] <= (~r0); end default: begin r1[(i1[1:0]) -: 27] <= (i1 < r1); end endcase end if ((i0[(7 - i1[0:0] * 1) -: 3] >>> 39)) begin if ((r0 - c0b)) begin r1[((3 - i2[0:0]) * 53 + 7) +: 53] <= {2{(~i1)}}; r1[(i2[2:0]) -: 51] <= r1[38:25]; end else begin r1 <= (^((r1[22:7] << 19) << 2)); end end else begin r1[((3 - i1[1:0]) * 4 + 7) -: 57] <= c0b[(i0[3:0]) +: 9]; end end
always_ff @(posedge clk) begin case (4'(5'h1a)) 4'd8: begin r2[((2 - i0[1:0]) * 8 + 1) +: 7] <= {c0b, r2}; end 4'd12: begin r2[(31 - i0[3:0] * 1) -: 6] <= (((i1 > 5'hf) | (r1[123:84] ? r2 : i3)) + ((i3 != c0a) ^ (i0 <<< 32'sh0))); end 4'd3: begin r2 <= {i0, i0}; end 4'd6: begin r2[((7 - i1[1:0]) * 8 + 0) -: 14] <= 8'(r1[(i2[1:0]) +: 34]); end default: begin r2[(i1[1:0] * 1) +: 5] <= r2[11:5]; end endcase end
assign o_c0a = c0a;
assign o_c0b = c0b;
assign o_r0 = r0;
assign o_r1 = r1;
assign o_r2 = r2;
endmodule
