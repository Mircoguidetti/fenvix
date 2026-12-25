module m800400031(input clk, input [1:0] i0, input signed [4:0] i1, input [2:0] i2, output [95:0] o_c0a, output [47:0] o_c0b, output [127:0] o_c1a, output [95:0] o_c1b, output [127:0] o_r0, output [47:0] o_r1, output [95:0] o_r2);
logic [95:0] c0a;
logic signed [47:0] c0b;
always_comb begin c0a = (|(-i0)); c0b = ($signed(i2) + (|i0)); c0a = ((i0 << i0) >> 11); c0a[((7 - i1[3:0]) * 8 + 0) -: 26] = ($unsigned(i0) * (4'sha ? i0 : i0)); if ((32'h0 ~^ i0)) begin case (3'(i2)) 3'd2: begin c0b[(i0[1:0] - 0) -: 7] = ((i2 >= i1) * (^i0)); end 3'd7: begin c0a[(i2[1:0] * 4 + 72) +: 20] = 4'(i0); end default: begin c0b = $signed(i0); end endcase c0b[((3 - i2[1:0]) * 1) -: 6] = $unsigned(((i0 ? i2 : i0) ? (i2 ? i1 : i1) : (i0 >>> 24))); end else begin case (2'(i0)) 2'd1: begin c0b[(i1[1:0] * 1) -: 19] = ({(i2 + i2), (|i1[2:1])} & ((i2 + i2) ? (&i1) : $unsigned(i0))); end 2'd0: begin c0a[(i0[0:0] * 4) +: 11] = i2; end 2'd3: begin c0a = (!((i2 ~^ i1[{i2[0:0], 3'd0} -: 2]) - (i1 - i0))); end 2'd2: begin c0b[((47 - i1[2:0]) * 8) -: 12] = ({8'h80, 16'(i1)} ^ (~|(i2 ? 32'sh7303a397 : i0))); end default: begin c0a = (8'sh0 & 8'hf); end endcase end end
logic [127:0] c1a;
logic signed [95:0] c1b;
always_comb begin c1a = ({i0, i0} + 5'(c0a)); c1b = {{4{i2}}, (i0 | c0b)}; c1a[((127 - i0[1:0]) * 1) +: 17] = (~(32'(i2) * {i1, 5'h1f})); c1b[((3 - i1[2:0]) * 8 + 0) -: 45] = ((i2 ? i1 : 32'h1) | (c0a[(i1[1:0] - 0) -: 3] + i0)); if ((i2 + c0b)) begin case (4'(i1)) 4'd9: begin c1b = (i1[0:0] || c0b); end 4'd4: begin c1b[((96 - i0[0:0]) * 1) -: 46] = ((i1[4:1] & i1) & 32'h4); end default: begin c1b[(i2[0:0] - 2) -: 38] = 32'(c0b); end endcase end else begin c1b = (!(i2 ? i0 : c0b[(24 - i0[0:0]) +: 24])); end end
logic [127:0] r0;
logic [47:0] r1;
logic [95:0] r2;
logic [31:0] a0 [4];
always_ff @(posedge clk) begin case (4'(r0)) 4'd11: begin r0[(i0[1:0] * 8 + 7) +: 50] <= (c1b ? c1b : i0); end 4'd0: begin r2[((3 - i2[0:0]) * 2 + 3) -: 2] <= i1; end 4'd6: begin r1 <= (4'shd ? i2 : r2); end default: begin a0[3] <= ((r0 ? 16'h0 : r2[55:37]) ^ (32'sh80000000 <<< 34)); end endcase if ((r2 ~^ 32'hffffffff)) begin r0[((111 - i1[2:0]) * 8) -: 17] <= (((a0[i0] || 4'she) <= (c0b[(47 - i0[1:0] * 13) +: 13] & 32'sh80000000)) * 5'((c0b >= a0[(3 - i0[1:0])]))); a0[i2 % 4] <= (($signed(8'sh2b) + (4'h8 - c0b)) >>> 8'h0); end if ((16'hffff + 8'h80)) begin case (4'(c0a)) 4'd1: begin r2[(i2[2:0] * 4) -: 10] <= (8'sh1 > c0b); end 4'd8: begin r2[(95 - i2[2:0] * 1) -: 19] <= {1{r1}}; end 4'd2: begin r0[(108 - i1[2:0]) -: 20] <= (i2 ? i0 : a0[(i0 + 2)]); end default: begin a0[i2][{i2[2:0], 2'd3} +: 1] <= (((r0[25:6] ? 5'h11 : i2) & (|r1)) - ((16'sh8000 ? i1 : i1) | (r1 * c0a))); end endcase case (4'(r0)) 4'd15: begin a0[(3 - i2[1:0])] <= (&(&{3{i0}})); end 4'd8: begin r1[(47 - i0[1:0] * 13) -: 13] <= 5'((&4'(c0a))); end 4'd6: begin r1[(i1[3:0]) -: 17] <= $unsigned(i2); end default: begin r1 <= {(a0[i2 % 4] ~^ c1b), $unsigned(a0[i0 % 4])}; end endcase end case (4'(16'h1)) 4'd11: begin a0[i0] <= (((c0a ^ c0b[16:4]) * (i1 - 5'h10)) ^ i1); end 4'd8: begin r1 <= ((8'h0 + i2) <<< 3); end 4'd0: begin r0[(121 - i1[0:0]) +: 7] <= {2{c0b}}; end 4'd15: begin r1[(i2[1:0] * 4) -: 8] <= $unsigned(i0); end 4'd2: begin r2 <= ((|r1) ? (8'hf3 >= c1b[{i1[1:0], 3'd3} +: 46]) : i0); end default: begin r2[(i2[1:0]) -: 6] <= {i1, {c1b, c0a}}; end endcase end
assign o_c0a = c0a;
assign o_c0b = c0b;
assign o_c1a = c1a;
assign o_c1b = c1b;
assign o_r0 = r0;
assign o_r1 = r1;
assign o_r2 = r2;
endmodule
