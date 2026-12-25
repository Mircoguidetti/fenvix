module m800200020(input clk, input signed [2:0] i0, input signed [94:0] i1, input [63:0] i2, input [96:0] i3, output [0:0] o_c0a, output [32:0] o_c1a, output [66:0] o_c2a, output [96:0] o_r0, output [0:0] o_r1, output [129:0] o_r2);
logic [0:0] c0a;
always_comb begin c0a = 95'({i1, i1}); if ({i3, i1[{i0[2:0], 3'd3} +: 46]}) begin c0a = (((i3 ? i2[(i0[2:0] * 8) -: 6] : i0) <<< 31) & $signed({130'hb, i1})); c0a = i2[17:16]; end else begin case (3'(i0)) 3'd2: begin c0a = (8'h7f && 95'sha); end 3'd0: begin c0a = ((128'h7fffffffffffffffffffffffffffffff && i2) | (i0 ^ i1[(87 - i0[2:0]) +: 8])); end default: begin c0a = (({1{i0}} - (i1[(i0[0:0] * 1) +: 25] - i0)) ? ((i0 ? i1[33:2] : i0) != (!130'h3dfc11456df1c5c97238811b2a6e8f735)) : ((65'h10000000000000000 ? i0 : i2) ~^ (97'h1000000000000000000000000 <<< 17))); end endcase end if (i1[((7 - i0[0:0]) * 1) -: 30]) begin c0a = (i2 <= i2); c0a = (96'(i2) >> 18); end end
logic [32:0] c1a;
always_comb begin c1a = ((i1[42:8] - i1) + (i2 == i1)); case (4'(i2)) 4'd8: begin c1a[(c0a[0:0]) +: 5] = 33'(((i1 >>> i3[(i0[0:0] * 10 + 65) +: 10]) << i3)); end 4'd15: begin c1a = $unsigned({i3, i1}); end 4'd0: begin c1a = {(97'(i2) - (i3 * i0)), 33'((!c0a))}; end 4'd7: begin c1a[(i0[2:0] * 4) +: 13] = ({2{(i0 + i2)}} >>> 36); end default: begin c1a = (i0 + i3[30:4]); end endcase c1a = (c0a * (i3[(82 - c0a[0:0]) +: 15] + 64'shbf47130ae8782484)); end
logic [66:0] c2a;
always_comb begin c2a = $signed((96'h9 > c0a)); if (64'(i0)) begin if ((^8'h0)) begin c2a = (128'shffffffffffffffffffffffffffffffff >>> c0a); c2a = (c0a || i2); end else begin c2a = (|i0); end end if (65'(1'sh0)) begin c2a = (i2[9:2] ^ i0); if ((-c0a)) begin c2a = (~(i3 >>> 35)); c2a = ((~|(i2[63:34] >> c1a)) ~^ (^(64'she5a2123f400c2130 == c0a))); end else begin c2a = 128'h9a74c7194046177b913b3db0f5245487; c2a = i0; end end c2a = (^(i1 + i3)); end
logic [96:0] r0;
logic signed [0:0] r1;
logic signed [129:0] r2;
logic [7:0] a0 [3];
always_ff @(posedge clk) begin r0 <= 33'(((a0[c0a] - i3) - (|i3[(r1[0:0] - 2) +: 46]))); a0[(r1 + 0)] <= {{4{(r1 ^ i1)}}, {1{{33'hffffffff, i1}}}}; r0 <= (|r1); if ((i0 <<< r2)) begin r0 <= c2a; end end
always_ff @(posedge clk) begin r1 <= a0[2]; end
always_ff @(posedge clk) begin r2[(r1[0:0] - 0) +: 23] <= ({(^i3), (i3 & r1)} && (i1[(r1[0:0]) +: 4] >> 21)); end
assign o_c0a = c0a;
assign o_c1a = c1a;
assign o_c2a = c2a;
assign o_r0 = r0;
assign o_r1 = r1;
assign o_r2 = r2;
endmodule
