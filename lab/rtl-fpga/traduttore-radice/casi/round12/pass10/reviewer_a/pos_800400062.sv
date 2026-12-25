module m800400062(input clk, input signed [3:0] i0, input signed [3:0] i1, input [4:0] i2, input [1:0] i3, output [95:0] o_c0a, output [31:0] o_c1a, output [95:0] o_r0);
logic [95:0] c0a;
always_comb begin c0a = (|(16'h1 | i2)); c0a = ((i0 == 5'sh1e) ~^ (i1 & i0)); c0a[((2 - i0[1:0]) * 4 + 1) +: 1] = {1{i3}}; if (i2) begin if ((i0[(3 - i2[3:0]) +: 1] & i1[1:0])) begin c0a = ((i2[1:0] << i3) ? {3{i1[(i3[1:0] * 4 + 2) -: 1]}} : (~|i3)); c0a = (({i3, i3} + $signed(i3)) & (4'sh9 & (&i2))); end if ((i0 && i1[1:0])) begin c0a[(53 - i0[1:0]) -: 43] = (i1 + 32'sh0); c0a[((96 - i2[1:0]) * 4) +: 5] = (i2[1:1] ? i2 : i2); end else begin c0a[((4 - i1[2:0]) * 8 + 7) -: 47] = ((i1 + (i2[(i3[1:0] - 0) -: 1] ~^ i1)) ^ (!(&i1[2:1]))); c0a = ((32'(i3) & (16'h8c80 * i3)) ? ({16'h4, i1} + (i0 != i1[(i3[1:0] * 2) +: 2])) : (-i1)); end end else begin if ({2{i2}}) begin c0a[(i0[3:0] * 1) +: 48] = {i2, i3}; end else begin c0a = ((~i1) ? (^16'h8000) : (i0 ^ 8'hff)); c0a[(95 - i0[1:0] * 8) +: 26] = (8'h0 << i0); end c0a[(i1[3:0]) -: 25] = {i2, {16'shffff, 5'h10}}; end end
logic signed [31:0] c1a;
always_comb begin c1a = ((i3 - i0[1:1]) >> i3);  end
logic [95:0] r0;
logic [15:0] a0 [2];
always_ff @(posedge clk) begin if ((i3 != i2)) begin case (4'(i0)) 4'd10: begin r0 <= (-16'h8000); end default: begin r0 <= {({c1a[((7 - i2[3:0]) * 4) +: 4], c1a[((23 - i1[2:0]) * 1) -: 9]} + $unsigned(i2)), i0}; end endcase end else begin a0[(1 - i0[1:0])] <= (({1{r0}} - (r0[31:19] - i1)) + ((c1a[30:4] * i0) - (i0[2:0] + 8'h0))); end r0 <= ({(~|c0a), (i1[((0 - i1[1:0]) * 1 + 2) -: 1] ~^ 8'hdb)} ? 4'((c0a - i0)) : ((a0[i3] - c1a[(23 - i2[3:0]) +: 9]) ^ (i3 <<< 9))); end
assign o_c0a = c0a;
assign o_c1a = c1a;
assign o_r0 = r0;
endmodule
