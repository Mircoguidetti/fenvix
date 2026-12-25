module m800200078(input clk, input signed [66:0] i0, input [129:0] i1, input signed [0:0] i2, output [64:0] o_c0a, output [31:0] o_c1a, output [66:0] o_c1b, output [66:0] o_r0, output [95:0] o_r1);
logic [64:0] c0a;
always_comb begin c0a = ((i2 | i0) + (67'sh0 + i0[(i2[0:0]) -: 8]));  end
logic [31:0] c1a;
logic [66:0] c1b;
always_comb begin c1a = {i1, (i0 >= i1)}; c1b = ((i2 <<< i0) > $signed(i2)); case (4'(i0)) 4'd9: begin c1a[((2 - i2[0:0]) * 4 + 6) +: 2] = (c0a <= c0a); end 4'd0: begin c1a[((3 - i2[0:0]) * 8) +: 16] = (!i2); end default: begin c1b[(i2[0:0] - 2) +: 19] = (|(i2 << 28)); end endcase end
logic [66:0] r0;
logic [95:0] r1;
always_ff @(posedge clk) begin r0[{i2[0:0], 2'd0} +: 5] <= (128'hd91a63d8c8037aea75b8e4310e44145a ? i0[(66 - i2[0:0] * 13) +: 13] : r1); r0 <= (-((r1 >= i2) >>> 32)); if ($signed(c1a)) begin case (4'(i0[(66 - i2[0:0] * 5) +: 5])) 4'd8: begin r0 <= ((i2 ^ r0) + $signed(96'sh1)); end 4'd6: begin r0 <= c1a; end 4'd13: begin r0[(i2[0:0]) -: 19] <= (c0a - 95'h7fffffffffffffffffffffff); end 4'd3: begin r0 <= {(i1 >> 8'hb), $signed(i0[35:24])}; end 4'd0: begin r0 <= ((97'sh1 + r0) != (i1 ~^ 1'sh0)); end default: begin r0 <= 95'($signed(c1a[(i2[0:0]) +: 7])); end endcase r0[(i2[0:0] - 2) +: 3] <= (95'h0 ? c1a[13:10] : i1); end else begin if ((c1a[(i2[0:0]) +: 15] && r0)) begin r0 <= (-r0); end else begin r0[((4 - i2[0:0]) * 8 + 3) -: 6] <= 65'({65'h1, 8'sh80}); end end end
always_ff @(posedge clk) begin if ((96'sh7 << c1b)) begin r1[(73 - i2[0:0]) +: 23] <= (c1b - ($unsigned(i0) ? (i2 > 128'h7fffffffffffffffffffffffffffffff) : (r0 | c1b))); end else begin if ((c1a & i0)) begin r1 <= 1'h0; r1 <= $unsigned(r0[34:17]); end else begin r1 <= {{r1, (c1a - c1a[(i2[0:0]) -: 1])}, (&130'(65'h0))}; r1 <= (r0 >>> 26); end r1 <= 1'((~|$signed(i0[((7 - i2[0:0]) * 8) +: 30]))); end if ((32'shffffffff >> r1)) begin r1[(i2[0:0] * 4 + 70) +: 13] <= (i1 <<< 25); end r1 <= (-((r1[(i2[0:0]) -: 7] >= c0a) ? i0 : (i2 ^ i2))); case (4'(i1)) 4'd8: begin r1 <= 96'($signed(i1)); end default: begin r1 <= (r1 ? (130'h1ffffffffffffffffffffffffffffffff ~^ r0) : $signed(c0a)); end endcase end
assign o_c0a = c0a;
assign o_c1a = c1a;
assign o_c1b = c1b;
assign o_r0 = r0;
assign o_r1 = r1;
endmodule
