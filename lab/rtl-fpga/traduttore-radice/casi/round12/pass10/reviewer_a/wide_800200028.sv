module m800200028(input clk, input signed [94:0] i0, input signed [96:0] i1, input [3:0] i2, input [127:0] i3, output [127:0] o_c0a, output [32:0] o_c0b, output [66:0] o_r0, output [63:0] o_r1);
logic [127:0] c0a;
logic signed [32:0] c0b;
always_comb begin c0a = ((i0[{i2[1:0], 3'd1} +: 6] <= i0) << 5); c0b = {95'(i1), i3[((3 - i2[0:0]) * 4 + 1) +: 22]}; c0b = (($signed(i1) ? (i2 <<< 21) : (i0 & i3[(i2[2:0] - 0) -: 62])) ? ((95'sh7fffffffffffffffffffffff - i3[(i2[1:0]) +: 26]) - (i0 - i0)) : $unsigned((i1[11:9] ? i0 : i1))); end
logic [66:0] r0;
logic [63:0] r1;
always_ff @(posedge clk) begin r1[(i2[0:0]) -: 1] <= (&128'sh7fffffffffffffffffffffffffffffff); r1 <= (^((i0[48:13] >> i0[{i2[1:0], 3'd2} +: 3]) * (i3 & 8'sh80))); if ((128'h1 >>> i0)) begin r1 <= (!i3); end r1 <= (33'sh1d287b09e ~^ r0[51:32]); end
assign o_c0a = c0a;
assign o_c0b = c0b;
assign o_r0 = r0;
assign o_r1 = r1;
endmodule
