module m800200007(input clk, input signed [1:0] i0, input [2:0] i1, input [95:0] i2, output [63:0] o_c0a, output [94:0] o_c0b, output [95:0] o_r0, output [94:0] o_r1);
logic [63:0] c0a;
logic [94:0] c0b;
always_comb begin c0a = (i2 ^ i2[(i0[1:0] * 38) +: 38]); c0b = ((i2 != i0) ? {4{65'h10000000000000000}} : (i2[41:30] & i0));  end
logic signed [95:0] r0;
logic [94:0] r1;
logic signed [31:0] a0 [4];
always_ff @(posedge clk) begin r0 <= (64'h1 & c0b[37:33]); if ($unsigned(8'sh7f)) begin a0[(3 - i1[1:0])][((32 - i1[0:0]) * 4) +: 12] <= ($unsigned((i1 >= 130'h200000000000000000000000000000000)) ? ((33'sh1ffffffff >>> 34) >>> 14) : ((c0a[(i0[1:0]) -: 30] - c0a) <<< a0[(i1 + 1)])); r0 <= ((~|r1[35:11]) + {i0, a0[(i1 + 0)]}); end r1 <= (r0[{i1[2:0], 3'd3} -: 42] <= c0b); end
assign o_c0a = c0a;
assign o_c0b = c0b;
assign o_r0 = r0;
assign o_r1 = r1;
endmodule
