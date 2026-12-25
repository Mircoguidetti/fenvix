module m800400004(input clk, input [31:0] i0, input [31:0] i1, input [4:0] i2, input signed [3:0] i3, input [1:0] i4, output [95:0] o_c0a, output [95:0] o_c1a, output [95:0] o_c1b, output [63:0] o_c2a, output [95:0] o_c2b, output [63:0] o_r0, output [31:0] o_r1);
logic signed [95:0] c0a;
logic signed [95:0] c1a;
logic [95:0] c1b;
always_comb begin   c1b = {2{$signed(c0a)}}; if (1'b1) begin if ((i3[2:2] ? 5'sh0 : i3)) begin c1a = i0; end c1b[((2 - i4[1:0]) * 1 + 4) -: 8] = ((i1 || i2) <= 32'(i4)); end end
logic [63:0] c2a;
logic signed [95:0] c2b;
always_comb begin   c2b = 4'((^i2[(i4[1:0] - 2) +: 1])); if ($signed(i3)) begin if ((i2 ? i0 : 8'ha1)) begin c2a[(63 - i4[1:0] * 8) +: 20] = 5'sh0; end if ((i4 ^ i1)) begin c2a = (~i3); end else begin c2b[(i3[2:0]) -: 42] = 5'sh0; c2a = (i0[15:5] && i0); end end end
logic [63:0] r0;
logic [31:0] r1;
always_ff @(posedge clk) begin r1 <= 8'(i0); end
assign o_c0a = c0a;
assign o_c1a = c1a;
assign o_c1b = c1b;
assign o_c2a = c2a;
assign o_c2b = c2b;
assign o_r0 = r0;
assign o_r1 = r1;
endmodule
