module m800400001(input clk, input [2:0] i0, input [3:0] i1, input [3:0] i2, input [3:0] i3, output [63:0] o_c0a, output [63:0] o_c0b, output [95:0] o_c1a, output [47:0] o_c2a, output [47:0] o_c2b, output [63:0] o_r0, output [47:0] o_r1, output [127:0] o_r2);
logic signed [63:0] c0a;
logic [63:0] c0b;
always_comb begin c0a = ((i0 >>> i3) >>> i1); c0b = (i1 * (8'ha ^ i3)); c0a[((64 - i2[2:0]) * 8) +: 32] = {i2, i1[2:1]}; case (4'(i2)) 4'd12: begin c0a[(i1[3:0]) +: 19] = (i1[3:1] + i0); end 4'd6: begin c0b = ($signed((4'shc ~^ i3[{i2[1:0], 3'd2} +: 1])) & {1{(i1 + i0)}}); end default: begin c0a[((39 - i3[2:0]) * 4) +: 25] = (4'sh2 & i2[((3 - i2[1:0]) * 4) +: 1]); end endcase if ((~|i0)) begin c0b[((5 - i1[0:0]) * 4 + 3) -: 5] = (((i0 - i2) & (i0 + i1[(3 - i1[3:0] * 1) -: 1])) || ($signed(i2[3:2]) >= {i2[{i2[1:0], 2'd0} +: 2], i1})); end end
logic [95:0] c1a;
always_comb begin c1a = (32'(32'sh9203909e) ~^ (i2[1:1] + 32'shb0bde78b)); c1a[((0 - i0[0:0]) * 45 + 6) +: 45] = ((4'(c0b[{i2[0:0], 3'd3} +: 16]) >>> 11) << i3[((3 - i1[3:0]) * 1) +: 1]); end
logic [47:0] c2a;
logic signed [47:0] c2b;
always_comb begin c2a = ((c0b >>> i1[1:0]) <= $signed(c0b[(55 - i1[1:0]) +: 9])); c2b = (i3 - {c0b, i3[3:1]}); c2b[{i1[3:0], 2'd1} +: 3] = ((c1a ? c0b[25:4] : i3) >>> i0); c2a[(31 - i2[2:0]) -: 17] = ((^i1) >= (c0a - i1[0:0])); if ((i1[(i1[0:0] - 2) -: 2] >> c0b)) begin c2a[(47 - i3[0:0] * 8) -: 18] = (i3 ^ (c1a != i1)); end else begin c2a = (i2 >>> c0a); end end
logic [63:0] r0;
logic [47:0] r1;
logic [127:0] r2;
always_ff @(posedge clk) begin if ({2{i0}}) begin r0[(i1[0:0] * 8 + 38) +: 16] <= {4{((r0 ^ c1a[((4 - i3[3:0]) * 1 + 4) -: 45]) >>> 9)}}; end r1[(i2[2:0]) +: 24] <= (|c2b); end
assign o_c0a = c0a;
assign o_c0b = c0b;
assign o_c1a = c1a;
assign o_c2a = c2a;
assign o_c2b = c2b;
assign o_r0 = r0;
assign o_r1 = r1;
assign o_r2 = r2;
endmodule
