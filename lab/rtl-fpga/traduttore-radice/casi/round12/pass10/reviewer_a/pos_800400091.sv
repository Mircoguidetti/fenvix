module m800400091(input clk, input signed [4:0] i0, input signed [3:0] i1, input signed [4:0] i2, input signed [3:0] i3, output [127:0] o_c0a, output [47:0] o_c1a, output [47:0] o_c1b, output [63:0] o_c2a, output [127:0] o_r0);
logic signed [127:0] c0a;
always_comb begin c0a = ((&i0) + (5'h1 >> 39));  end
logic [47:0] c1a;
logic [47:0] c1b;
always_comb begin c1a = ((~|i3) ? (32'sh80000000 >= i2) : (|i1)); c1b = 16'((i2 <<< i3[{i3[1:0], 3'd3} -: 1]));  end
logic signed [63:0] c2a;
always_comb begin c2a = ($signed(8'h1) >> 5); c2a[((63 - i0[0:0]) * 20) +: 20] = ((c0a[((3 - i2[0:0]) * 8 + 6) +: 61] ? i2[3:2] : 5'h1f) >>> c1b); end
logic signed [127:0] r0;
logic [7:0] a0 [4];
always_ff @(posedge clk) begin if ((!16'h12aa)) begin r0 <= ((a0[(i1 + 3)] - c1a) ? (i0 * i1) : 4'(c2a)); end else begin a0[2][(i2[2:0]) +: 2] <= (!(32'h1 != r0)); if ($unsigned(a0[0])) begin r0[{i1[3:0], 3'd2} +: 56] <= (c0a ? i2 : c1b); end else begin a0[(i0 + 3)] <= (((c1a - a0[i0]) ^ (i1 >> c0a)) >>> 29); end end case (4'(i0)) 4'd3: begin r0[(i1[3:0] * 8 + 52) +: 4] <= i1; end 4'd9: begin a0[i0] <= ($unsigned((c0a ? i0 : c1b)) ? $unsigned((32'shffffffff ? c1b[(46 - i3[3:0]) -: 2] : c1a)) : ((5'hf ? c0a : 16'h7fff) + (8'h1 < i1))); end 4'd12: begin r0[((7 - i3[1:0]) * 1 + 2) -: 63] <= (c2a[((15 - i2[3:0]) * 4) -: 23] - c1a[27:20]); end default: begin a0[(i0 + 3)] <= ((i1 >>> a0[(i1 + 0)]) * (c1a | 16'h7fff)); end endcase end
assign o_c0a = c0a;
assign o_c1a = c1a;
assign o_c1b = c1b;
assign o_c2a = c2a;
assign o_r0 = r0;
endmodule
