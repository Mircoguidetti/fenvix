module m800400010(input clk, input signed [1:0] i0, input [31:0] i1, input signed [3:0] i2, output [63:0] o_c0a, output [95:0] o_c0b, output [95:0] o_c1a, output [63:0] o_c1b, output [47:0] o_c2a, output [63:0] o_r0, output [127:0] o_r1, output [95:0] o_r2);
logic signed [63:0] c0a;
logic [95:0] c0b;
always_comb begin c0a = ((i0 < i2) > (~|i1[(26 - i2[3:0]) -: 6])); c0b = ((i0 ^ i0) ~^ {i2, i0});  end
logic signed [95:0] c1a;
logic [63:0] c1b;
always_comb begin c1a = c0a; c1b = {4{(~|i0)}}; c1b[(i0[0:0]) +: 25] = c0a[36:34]; end
logic [47:0] c2a;
always_comb begin c2a = ((c1b - c1a) ~^ (~i2));  end
logic [63:0] r0;
logic signed [127:0] r1;
logic [95:0] r2;
always_ff @(posedge clk) begin r0[((1 - i2[1:0]) * 8 + 5) +: 29] <= i1; r0[((7 - i2[1:0]) * 26) -: 26] <= (|(i2[1:0] ? (8'sh1 ? c0a : 8'h80) : $unsigned(c0b[58:30]))); end
always_ff @(posedge clk) begin case (4'(r1)) 4'd11: begin r1 <= ((c1a[(i2[1:0] * 4 + 61) -: 1] >> r2) ? (i0 + 5'h0) : {c0a, r0}); end default: begin r1[(127 - i2[0:0] * 62) +: 62] <= (((c1a <= i0) - c1a[((96 - i0[1:0]) * 8) -: 30]) < ({i0, 32'h7fffffff} ? $signed(c0a) : c2a)); end endcase if (i0) begin r1 <= (r1 <= r0); end else begin r1 <= {4{((c0a >> 22) ? (c0b - i2) : (r2 - i2))}}; if ((16'hda00 ^ i0)) begin r1 <= (c2a ? i2 : c0a); end else begin r1 <= ($signed((i1 < c1a)) ? ((c0a[{i0[1:0], 2'd1} +: 3] * c0a) + (c1a[{i0[1:0], 3'd0} +: 5] == r0)) : ((c1b[52:3] >> c0a) <<< 29)); r1 <= (~c2a[(i0[1:0] - 1) -: 10]); end end end
always_ff @(posedge clk) begin r2[(i0[1:0] * 1 + 32) -: 15] <= c1b; if ((i2[(i2[1:0] * 1 + 1) +: 2] - c0a)) begin if (r2) begin r2[(i0[1:0] - 0) +: 28] <= (&r0); r2[(i0[1:0] * 4) +: 11] <= {5'h10, 32'hffffffff}; end end else begin r2[(i2[1:0] * 36) -: 36] <= (i0 && r0); end if ((~r0)) begin r2[(i2[3:0]) -: 24] <= {((c0a + 16'sh0) - i2), ((c1a == i2[(3 - i2[3:0]) -: 1]) << 15)}; end r2[(i0[0:0]) +: 6] <= (-c1b[49:40]); end
assign o_c0a = c0a;
assign o_c0b = c0b;
assign o_c1a = c1a;
assign o_c1b = c1b;
assign o_c2a = c2a;
assign o_r0 = r0;
assign o_r1 = r1;
assign o_r2 = r2;
endmodule
