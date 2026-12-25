module m800200032(input clk, input [31:0] i0, input [64:0] i1, input signed [31:0] i2, output [127:0] o_c0a, output [63:0] o_r0);
logic [127:0] c0a;
always_comb begin c0a = ((~i2) ~^ $signed(i2)); if (i2) begin c0a[(i1[2:0] - 0) -: 14] = $signed(33'(i2)); c0a = (({i1, 64'hfd5d17d6bee30ab4} ? (i2 | i0[{i1[3:0], 2'd3} +: 8]) : i0[6:6]) * ({1{i2[((7 - i1[0:0]) * 8 + 1) -: 4]}} << 7)); end else begin c0a = i0[((3 - i0[2:0]) * 1) +: 10]; end end
logic [63:0] r0;
always_ff @(posedge clk) begin if (i0) begin if ((i1 | i2[(31 - i0[2:0]) +: 1])) begin r0[((7 - i1[3:0]) * 1 + 3) +: 16] <= $signed(c0a); end else begin r0 <= $unsigned(i1); r0[(63 - i0[0:0] * 1) +: 13] <= c0a; end if ((~|i1)) begin r0 <= $signed((i2 >>> i2)); r0 <= (((i1 > i1[((3 - c0a[3:0]) * 8 + 7) +: 4]) > $unsigned(r0[18:9])) <= ((i1 + i0[12:5]) == {3{i0}})); end else begin r0 <= $signed((c0a ? i1[(c0a[3:0] * 8) +: 17] : r0[(i2[3:0]) -: 6])); end end else begin if ((128'h0 | i2[22:16])) begin r0[{c0a[1:0], 2'd3} -: 20] <= ((97'hffffffffffffffffffffffff & c0a[(r0[0:0] * 1 + 40) +: 18]) ? $signed(i1) : (^8'sh0)); r0 <= 130'(((r0 ^ i2) ? (^c0a) : $unsigned(r0))); end r0 <= (c0a < (r0 & (c0a >>> 27))); end end
assign o_c0a = c0a;
assign o_r0 = r0;
endmodule
