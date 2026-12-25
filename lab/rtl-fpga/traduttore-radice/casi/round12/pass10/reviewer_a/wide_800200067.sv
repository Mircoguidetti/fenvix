module m800200067(input clk, input [2:0] i0, input signed [32:0] i1, input signed [1:0] i2, output [0:0] o_c0a, output [64:0] o_c1a, output [66:0] o_r0, output [94:0] o_r1, output [95:0] o_r2);
logic [0:0] c0a;
always_comb begin c0a = ((-i2) & (i2 && 97'sh1b1488a19af4b1aa98effa0db)); if (i2) begin c0a = (i0 ? i0 : i2); end c0a = ((95'h7 ~^ i2) ^ (i0 | i1[(i0[2:0]) -: 10])); end
logic signed [64:0] c1a;
always_comb begin c1a = ((1'h1 - i0) >> i1);  end
logic signed [66:0] r0;
logic signed [94:0] r1;
logic [95:0] r2;
logic [4:0] a0 [5];
always_ff @(posedge clk) begin r0[(66 - i2[1:0] * 1) +: 26] <= c0a; r0 <= (($signed(a0[2]) - (r2[((6 - i2[1:0]) * 8 + 7) +: 48] <<< 20)) ? (8'sh0 <<< 16) : {{i1[17:14], c1a[24:23]}, (i2 - r2)}); end
always_ff @(posedge clk) begin r1 <= {a0[2], ((r2[(i2[1:0] - 2) +: 6] && a0[0]) ? (c1a ~^ i1[{i0[2:0], 3'd3} +: 2]) : (r0 - 97'h1))}; end
always_ff @(posedge clk) begin r2 <= (({1{r0}} | {128'hffffffffffffffffffffffffffffffff, c0a}) ? {(a0[(4 - i0[1:0])] << 23), i0} : ($unsigned(r0) >>> 11)); r2 <= ((c0a < i1[1:0]) ? (i0 - 97'h1fb24d3eda19ca7c82f324cf8) : (i0 ? r2 : c1a)); end
assign o_c0a = c0a;
assign o_c1a = c1a;
assign o_r0 = r0;
assign o_r1 = r1;
assign o_r2 = r2;
endmodule
