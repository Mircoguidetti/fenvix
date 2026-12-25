module m800100077(input clk, input [0:0] i0, output [2:0] o_c0a, output [0:0] o_c0b, output [31:0] o_c1a, output [2:0] o_c1b, output [3:0] o_c2a, output [0:0] o_r0, output [0:0] o_r1, output [1:0] o_r2);
logic [2:0] c0a;
logic [0:0] c0b;
always_comb begin c0a = (4'shf ~^ (i0 / i0)); c0b = ((i0 - i0) + 4'(i0)); c0b = (64'sh8000000000000000 % $signed(64'((i0 - i0)))); end
logic signed [31:0] c1a;
logic [2:0] c1b;
always_comb begin c1a = (|(c0a | c0b)); c1b = c0b; if ({c0a, c0a}) begin c1a[(17 - c0a[2:0]) -: 15] = (64'sh8000000000000000 % $signed(64'(4'sh8))); if ((32'sh80000000 % $signed(32'(i0)))) begin c1b = (i0 + c0a); end end else begin c1a = (~2'h1); if (16'(c0a)) begin c1a = i0; c1a[(31 - c0a[2:0] * 4) -: 13] = ((c0a - i0) - (i0 - 3'h3)); end else begin c1a = ((32'sh80000000 / $signed(32'((c0b / c0b)))) >> i0); c1a = ((32'sh80000000 % (33'h896245ca ? -32'sd1 : 32'sd4)) % 32'h7); end end if ({1'sh1, c0a}) begin if ((c0b & c0a)) begin c1b = 16'((c0a < c0b)); end c1b = (((c0a ^ i0) != 32'(c0b)) ? (32'sh80000000 / ({c0a, c0a} ? -32'sd1 : 32'sd3)) : (|(16'h8000 ? i0 : c0b))); end if ((32'sh7a8ec432 / 1'h0)) begin if ((&1'h1)) begin c1b = (32'sh80000000 / (i0 ? -32'sd1 : 32'sd2)); end else begin c1a[((25 - c0b[0:0]) * 8) +: 7] = (((1'h0 >= c0b) + (c0b ? c0a : i0)) == (i0 ^ (i0 != 8'h1))); end end end
logic signed [3:0] c2a;
always_comb begin c2a = ((c1a > c1a) << 1'sh0); if ((c0b - c0a)) begin if ((~c1b)) begin c2a = ((33'sh1 / 33'h1ffffffff) != (&c1a)); end if ((^c1a)) begin c2a = (32'sh80000000 / (c0b ? -32'sd1 : 32'sd1)); c2a = {(~|c0b), (8'sh89 % i0)}; end else begin c2a[(c0a[2:0] * 4 + 1) +: 1] = (~|2'h1); c2a = (i0 / (c0b % {4{c1a}})); end end c2a = (((c1b || c0b) ? (c0b % c1a) : (&i0)) * {(4'sh7 != i0), (i0 % c0b)}); end
logic signed [0:0] r0;
logic signed [0:0] r1;
logic [1:0] r2;
always_ff @(posedge clk) begin if ((i0 % c2a[((3 - c1b[2:0]) * 1) -: 1])) begin r0 <= (32'sh80000000 / (({c1b, r2} / (r1 % c2a)) ? -32'sd1 : 32'sd3)); r0 <= $unsigned((-2'sh0)); end else begin if ((33'ha54da6ca - c0b)) begin r0 <= $unsigned((c0a ? r0 : i0)); end else begin r0 <= (64'sh8000000000000000 % (2'(2'h0) ? -64'sd1 : 64'sd8)); r0 <= (r2 % {(c0b > c0a), (i0 % c0a)}); end end end
always_ff @(posedge clk) begin r1 <= ((32'sh80000000 / ((2'h1 - c0b) ? -32'sd1 : 32'sd7)) % r1); if ((c0b ? r1 : r1)) begin r1 <= (33'h0 % {r1, i0}); r1 <= (32'sh80000000 / (c0a ? -32'sd1 : 32'sd3)); end case (3'(c1a[23:21])) 3'd5: begin r1 <= ((r1 / c1a) ? $signed(1'h0) : (r1 - r1)); end 3'd3: begin r1 <= ((c0a / (r0 ^ r0)) >>> c0a); end default: begin r1 <= (((32'sh80000000 / $signed(32'(r2))) / (33'h1 ~^ r2)) % 3'h1); end endcase end
always_ff @(posedge clk) begin if ((c1b >>> 3'sh7)) begin if ((r1 + r1)) begin r2 <= (c1a >>> 37); end else begin r2 <= {2{(c2a ~^ c0a)}}; end end end
assign o_c0a = c0a;
assign o_c0b = c0b;
assign o_c1a = c1a;
assign o_c1b = c1b;
assign o_c2a = c2a;
assign o_r0 = r0;
assign o_r1 = r1;
assign o_r2 = r2;
endmodule
