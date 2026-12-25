module m800400004(input clk, input [31:0] i0, input [31:0] i1, input [4:0] i2, input signed [3:0] i3, input [1:0] i4, output [95:0] o_c0a, output [95:0] o_c1a, output [95:0] o_c1b, output [63:0] o_c2a, output [95:0] o_c2b, output [63:0] o_r0, output [31:0] o_r1);
logic signed [95:0] c0a;
always_comb begin c0a = ((-16'h7fff) | (i1 | i1)); c0a[(61 - i4[1:0]) -: 35] = 16'(i2); c0a = ((~{5'hf, i1}) != $signed(i0)); end
logic signed [95:0] c1a;
logic [95:0] c1b;
always_comb begin c1a = ($signed(i3) ~^ $signed(c0a)); c1b = {2{$signed(c0a)}}; if ((i2[{i3[0:0], 2'd2} +: 1] ^ i2)) begin if ((i3[2:2] ? 5'sh0 : i3)) begin c1a = i0; end c1b[((2 - i4[1:0]) * 1 + 4) -: 8] = ((i1 || i2) <= 32'(i4)); end end
logic [63:0] c2a;
logic signed [95:0] c2b;
always_comb begin c2a = (32'sh80000000 ? (i1[(21 - i3[0:0]) -: 11] - 8'hff) : {2{8'h7f}}); c2b = 4'((^i2[(i4[1:0] - 2) +: 1])); if ($signed(i3)) begin if ((i2 ? i0 : 8'ha1)) begin c2a[(63 - i4[1:0] * 8) +: 20] = 5'sh0; end if ((i4 ^ i1)) begin c2a = (~i3); end else begin c2b[(i3[2:0]) -: 42] = 5'sh0; c2a = (i0[15:5] && i0); end end end
logic [63:0] r0;
logic [31:0] r1;
logic signed [15:0] a0 [2];
always_ff @(posedge clk) begin if (a0[(i2 + 2)]) begin if ({r1[1:1], i1}) begin r0[((0 - i3[3:0]) * 16 + 2) +: 16] <= (i2 << 37); r0 <= {$unsigned(16'sh9), (c2a | i3)}; end case (3'(c1b[3:1])) 3'd7: begin a0[i4 % 2] <= ({(a0[(i2 + 1)] - r0), (i2 ^ a0[(i3 + 1)])} & c2b); end default: begin r0[(63 - i3[3:0] * 29) +: 29] <= ($signed(i2) & i3); end endcase end end
always_ff @(posedge clk) begin r1 <= 8'((i0 | c1b[((1 - i4[1:0]) * 1 + 0) +: 39])); end
assign o_c0a = c0a;
assign o_c1a = c1a;
assign o_c1b = c1b;
assign o_c2a = c2a;
assign o_c2b = c2b;
assign o_r0 = r0;
assign o_r1 = r1;
endmodule
