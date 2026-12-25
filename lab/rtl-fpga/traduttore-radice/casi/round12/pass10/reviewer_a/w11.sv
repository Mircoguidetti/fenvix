module m800400011(input clk, input [2:0] i0, input [4:0] i1, input [4:0] i2, input signed [15:0] i3, input [15:0] i4, output [47:0] o_c0a, output [127:0] o_c0b, output [47:0] o_r0, output [95:0] o_r1);
logic [47:0] c0a;
logic signed [127:0] c0b;
always_comb begin c0a = 32'((16'sh1 <<< 9)); c0b = {{i3[(i2[3:0] - 1) +: 3], i1}, (i4 >>> 24)}; if ({3{i4}}) begin c0b[(i1[2:0]) -: 63] = (((i3 ? i1 : i0) | 32'(i2[(i2[2:0] - 3) +: 1])) >> 17); end else begin c0a = ({4{i0}} + (i0 ? i4 : i4)); end c0b[(i2[2:0] - 0) +: 16] = (i0); end
logic [47:0] r0;
logic [95:0] r1;
logic [15:0] a0 [4];
always_ff @(posedge clk) begin if ((!16'sh1)) begin end if ((8'sh4d * c0a)) begin r1[{i1[1:0], 2'd1} +: 14] <= ((i0 ? i0 : c0b[19:13]) <= (a0[(3 - i2[1:0])] + c0a[38:30])); end else begin end end
assign o_c0a = c0a;
assign o_c0b = c0b;
assign o_r0 = r0;
assign o_r1 = r1;
endmodule
