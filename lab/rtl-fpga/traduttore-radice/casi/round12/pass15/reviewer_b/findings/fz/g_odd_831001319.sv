module t(input clk, input rst, input [15:0] a, input [7:0] b, input [1:0] c, output [3:0] o_v1, output [209:0] o_v2, output [4:0] o_v3, output [15:0] o_v5, output [2:0] o_v6, output [7:0] o_v9, output [17:0] o_v10);
 logic signed [3:0] v1;
 logic [74:5] v2 [0:2];
 logic [1:5] v3;
 logic [15:0] v5;
 logic signed [3:1] v6;
 logic [0:4] t7 [2:1];
 logic [-3:-1] t8;
 logic [1:0][1:0][1:2] v9;
 logic signed [2:1][2:0][2:0] v10;
 always_ff @(posedge clk) begin v3 <= (3'($countones(v2[(0 + int'(a[5:4] & 1))][25:14])) ^ ((v2[(0 + int'(a[5:4]) % 3)] inside {3, [0:9]}) ? $countones(v1[2]) : (6 | 5'sd1))); for (int i4 = 0; i4 >= -1; i4--) begin {v1, v2[i4+1][16:10]} <= $signed(v2[(0 + int'(b[3:0] & 1))][(5 + int'(a[3:0]) % 60) + 10 -: 11]); case (b[1:0]) 0: begin v1[3:0] <= {b[i4+1], a[6:2]}; end 2: begin {v2[i4+1], v3[1:5]} <= v3[1:4]; end default: begin v2[(0 + int'(c) % 3)] <= (v3[(1 + int'(a[3:0]) % 2) +: 4] >>> 1); casez (b[1:0]) 0: begin v3[i4+2] <= 1'd1; end 2'b1?: begin v1 <= i4; v1 <= a[(0 + int'(a[2:0]) % 16)]; v1[1:0] <= 2'd2; end default: begin v2[(0 + int'(b[3:0]) % 3)][63:61] <= c[1:1]; v1 <= 4'd6; end endcase end endcase v1 <= ((-(b) * (i4 * c[1:1])) - 40'({v3[i4+2], c[1:1]})); end end
 always @(posedge clk) begin t7 = '{default:'0}; t8 = '0; {t7[(1 + int'(a[2:0]) % 2)], t8[-2:-2]} = $countones(v1); t7[(1 + int'(a[2:0]) % 2)][2:2] = 8'((v2[(0 + int'(a[2:0] & 1))][28:17] ^ (-1 & v2[(0 + int'(c) % 3)]))); t8[-2:-1] = (($signed(t8) ^ ~(b[(0 + int'(c) % 1) +: 8])) | (~(c[1:1]) <<< b[2:0])); v5 <= v2[(0 + int'(a[5:4]) % 3)][(5 + int'(c) % 67) + 3 -: 4]; v6 <= $countones(b[7]); end
 always_ff @(posedge clk) begin if ((v1 != 8'h7)) begin ; end else begin case (b[1:0]) 0: begin v9[0] <= 4'd1; if (b[7]) begin v10[(1 + int'(a[2:0]) % 2)] <= $countones(b[(0 + int'(b) % 7) + 1 -: 2]); v9 <= (v3[1:5] <<< c); v9 <= c; end {v10, v9[0][(0 + int'(a[2:0]) % 2)][(1 + int'(a[2:0]) % 2)]} <= (c + ((v5[7] ^ '0) - (b * a[9:0]))); end 2: begin v10[1] <= v10; for (int i11 = 0; i11 <= 1; i11++) begin v10 <= b[i11]; v9[0][i11] <= 2'd3; v10[(1 + int'(a[2:0]) % 2)] <= (v5 - v3[(1 + int'(a[3:0]) % 4) + 1 -: 2]); end if ((v5 == 3'(b))) begin v9 <= a; v9[1][(0 + int'(a[5:4]) % 2)][1:2] <= v3[(1 + int'(a[3:0]) % 1) +: 5]; end else begin v9[0][(0 + int'(c) % 2)] <= v10[2]; v9[(0 + int'(a[5:4]) % 2)] <= ((v5 inside {1, [0:25]}) ? (a[2] ? v9[(0 + int'(a[2:0] & 1))][0][1:2] : v9) : 11); end end  endcase v10 <= (v3[(1 + int'(a[3:0]) % 1) +: 5] ^ ((^b) ? b[(0 + int'(b[3:0]) % 8)] : (c[(0 + int'(a[5:4] & 1))] - -1))); if (((v6 == v1[3:2]) || (v9[(0 + int'(b[3:0]) % 2)][(0 + int'(b[3:0] & 1))][2] inside {0, [3:12]}))) begin v9 <= 3'(v1[3]); end end v10[(1 + int'(c) % 2)][2][0:0] <= ((v6 inside {1, [2:7]}) ? {v6[(1 + int'(b) % 2) + 1 -: 2], v3[(1 + int'(c) % 5)]} : $countones(c[0])); end
 assign o_v1 = v1;
 assign o_v2 = {v2[0], v2[1], v2[2]};
 assign o_v3 = v3;
 assign o_v5 = v5;
 assign o_v6 = v6;
 assign o_v9 = v9;
 assign o_v10 = v10;
endmodule
