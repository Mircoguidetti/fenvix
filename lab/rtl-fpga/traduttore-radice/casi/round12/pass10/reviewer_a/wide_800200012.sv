module m800200012(input clk, input signed [63:0] i0, input [64:0] i1, input signed [4:0] i2, output [127:0] o_c0a, output [66:0] o_c0b, output [127:0] o_c1a, output [129:0] o_c1b, output [64:0] o_c2a, output [96:0] o_r0, output [127:0] o_r1, output [31:0] o_r2);
logic [127:0] c0a;
logic signed [66:0] c0b;
always_comb begin c0a = {4{(|i0)}}; c0b = (&(i0 - i1[45:30])); case (4'(i2)) 4'd12: begin c0a = (i2[0:0] - i0); end 4'd6: begin c0a = i0; end 4'd1: begin c0b[(i2[2:0]) +: 31] = $signed(i1); end 4'd0: begin c0b[(i2[3:0] * 4 + 42) +: 15] = (i1 == 95'sh1); end 4'd2: begin c0a[(127 - i2[3:0] * 8) +: 48] = i2[0:0]; end default: begin c0a = 128'((32'sh7c696d7b | (96'hb7d2e9148581d5b13b1b146 <= i1))); end endcase case (4'(i2)) 4'd0: begin c0b[((6 - i2[0:0]) * 8 + 6) +: 18] = (&i1[(i2[0:0] * 4) +: 1]); end default: begin c0b = (((i1[38:9] ? i1 : i1) ? (i2 && i2[(i2[1:0] * 8) +: 1]) : i0) | {(i0 >= i2), (i1 ? 8'hff : i0)}); end endcase end
logic signed [127:0] c1a;
logic [129:0] c1b;
always_comb begin c1a = i2[0:0]; c1b = (^(i0 ? c0b[6:6] : i2)); if (i0) begin c1a = $unsigned(((|i0) + (i2 - c0a))); c1b[((129 - i2[1:0]) * 8) -: 4] = (c0b[36:32] >> 0); end if ((c0b ? 64'h7fffffffffffffff : i2)) begin c1b[(i2[1:0]) +: 51] = $signed(130'sh1); if ((c0b && i2)) begin c1a = (!(i0 - i1)); c1a = (c0b ~^ (~|i0)); end else begin c1b = (65'(i0) ? (^c0a) : (i0[(i2[3:0] - 0) -: 22] ? i1 : c0b[((66 - i2[1:0]) * 8) +: 30])); end end end
logic signed [64:0] c2a;
always_comb begin c2a = $signed((!c1a[(i2[2:0] - 0) -: 24])); c2a[(i2[0:0] - 3) -: 28] = (8'((64'sha ~^ 67'sh0)) << c0a[53:10]); if (c1b[113:18]) begin c2a = (67'ha + 32'shbcf8f1e6); c2a = {c1b, c0a}; end else begin if ({2{i0}}) begin c2a = $unsigned({4{c0b}}); end else begin c2a[(54 - i2[1:0]) -: 11] = ({3{i0[(i2[3:0]) +: 22]}} + i1); c2a = (i1 >= i0); end c2a = c0b; end end
logic signed [96:0] r0;
logic [127:0] r1;
logic signed [31:0] r2;
always_ff @(posedge clk) begin if ($signed(128'h7fffffffffffffffffffffffffffffff)) begin r0[{i2[0:0], 3'd3} +: 24] <= (c2a ? 65'h5 : c1a[61:12]); end case (4'(r1)) 4'd2: begin r0 <= ({4{(c0b >>> c0b)}} || ((c2a | r0) - (r0[1:0] - i2))); end 4'd5: begin r0 <= {i2[4:0], c0a}; end 4'd15: begin r0 <= (r2 - c0b); end 4'd9: begin r0 <= (((^r0) >> i0) + ((96'hffffffffffffffffffffffff - 8'sh6) - (r0 <= r1[(i2[0:0] - 0) -: 55]))); end 4'd11: begin r0 <= (97'sh1 * c0b); end default: begin r0 <= ((r0[{i2[3:0], 2'd2} -: 27] ? r2 : 8'h46) + (&c1a)); end endcase end
always_ff @(posedge clk) begin case (4'(c1b)) 4'd15: begin r1 <= (((64'hffffffffffffffff > r1) || (c0a ? r0 : c1a)) - r0[59:39]); end 4'd10: begin r1 <= (c2a[(i2[2:0] * 8) +: 11] || c1b[79:28]); end 4'd1: begin r1 <= {4{(c2a[27:9] | 128'(c0a))}}; end default: begin r1 <= (c0b[((7 - i2[2:0]) * 4) +: 19] + ((c0a[106:9] << r0) ? (r2 << r2[24:6]) : (^i0[44:27]))); end endcase r1 <= (!96'sh7fffffffffffffffffffffff); r1[(i2[1:0] - 0) +: 11] <= c0b; end
always_ff @(posedge clk) begin r2[(i2[3:0] * 1 + 4) -: 15] <= (((~c2a) >> 34) * c0b); r2 <= (((~r2[7:0]) - (~|r2)) ^ (-c1a[91:0])); r2[(i2[1:0] - 2) -: 3] <= c1b; if ((&c1a)) begin r2 <= ((i1[35:16] ^ c2a) & (~c1a)); end end
assign o_c0a = c0a;
assign o_c0b = c0b;
assign o_c1a = c1a;
assign o_c1b = c1b;
assign o_c2a = c2a;
assign o_r0 = r0;
assign o_r1 = r1;
assign o_r2 = r2;
endmodule
