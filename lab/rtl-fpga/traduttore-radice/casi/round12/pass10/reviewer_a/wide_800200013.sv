module m800200013(input clk, input [127:0] i0, input signed [7:0] i1, input signed [64:0] i2, input [4:0] i3, output [96:0] o_c0a, output [94:0] o_c0b, output [64:0] o_c1a, output [66:0] o_r0, output [0:0] o_r1, output [129:0] o_r2);
logic [96:0] c0a;
logic [94:0] c0b;
always_comb begin c0a = {(67'sh7ffffffffffffffff < i1[3:2]), (i1 >>> 19)}; c0b = (~|i1); c0b[{i1[2:0], 3'd1} +: 46] = (i3[(i3[2:0] * 8 + 2) +: 2] > i0); end
logic [64:0] c1a;
always_comb begin c1a = ((33'sh0 + 130'hd) ? {i3[(4 - i1[2:0]) +: 1], c0b[52:4]} : $unsigned(i2)); c1a = ({(c0b[81:52] * i2), (c0a - i1)} * ($unsigned(i2) >> 6)); end
logic signed [66:0] r0;
logic [0:0] r1;
logic signed [129:0] r2;
always_ff @(posedge clk) begin r0 <= {r0, 1'h1}; end
always_ff @(posedge clk) begin r1 <= {(32'sh1c1a83e3 - i0[43:2]), (-r0)}; if ((i3 < c0b)) begin case (1'(r1)) 1'd0: begin r1 <= i0; end 1'd1: begin r1 <= i2; end default: begin r1 <= {$unsigned(r1), r1}; end endcase r1 <= (c0b - ((r2 ? i0[(127 - r1[0:0] * 17) +: 17] : c0a) + (r1 + r2[0:0]))); end else begin r1 <= (i2 == ((i0[(r1[0:0] * 8) +: 38] + r2) ? (~|r0[{i1[0:0], 3'd0} -: 15]) : (128'shf & 67'h3ffffffffffffffff))); end r1 <= 95'(i1); r1 <= ((c0a[28:1] ? r2[(r1[0:0] - 0) -: 6] : c0a) || (1'sh1 << i3[(i1[1:0]) -: 2])); end
always_ff @(posedge clk) begin if ($signed(r2)) begin r2 <= (({4{c0b}} <<< 95'h400000000000000000000000) << 12); end else begin r2 <= ((i3 ? 32'h9e81576a : r2) & r0); end end
assign o_c0a = c0a;
assign o_c0b = c0b;
assign o_c1a = c1a;
assign o_r0 = r0;
assign o_r1 = r1;
assign o_r2 = r2;
endmodule
