// piece structure
module case_999510007_u0_p1 #(parameter N = 4, parameter [3:0] K = 1) (input clk, input [7:0] x, output reg [N-1:0] o);
  reg [N-1:0] t = K;
  generate if (N > 6) begin : g always @(posedge clk) t <= t + x; end else begin : g always @(posedge clk) t <= t - x[3:0]; end endgenerate
  always @(posedge clk) o <= t + K;
endmodule
module case_999510007_u0(input clk, input rst, input rst_n, input [0:0] a, input [3:0] b, input signed [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [31:0] g, output reg [32:0] q0, output reg signed [7:0] q1, output reg [11:0] q2, output reg signed [32:0] q3);
  reg signed [15:0] r0 = 16'd64322;
  always @(posedge clk or posedge rst) if (rst) r0 <= 16'd52795; else r0[11:0] <= ((f >= 4'd15) ? (f < a) : (e ^ f));
  always @(posedge clk) q0 <= r0;
  wire [7:0] y1; wire [4:0] z1; case_999510007_u0_p1 #(.N(8)) a1 (clk, d, y1); case_999510007_u0_p1 #(.N(5), .K(12)) b1 (.clk(clk), .x(e), .o(z1));
  always @(posedge clk) q1 <= y1 - z1;
  typedef enum logic [2:0] {S2A = 2, S2B = 0, S2C = 5, S2D = 3} t2; t2 s2, n2;
  always_comb begin n2 = s2; case (s2) S2B: if (((a >= b[3:0]) != (b * a))) n2 = S2D; S2A: if (b) n2 = S2C; else n2 = S2D; default: ; endcase end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) s2 <= S2D; else s2 <= n2;
  always_ff @(posedge clk) q2 <= s2 == S2B ? ((a + 5'sd11) >= (a >>> 2)) : s2;
  typedef enum logic [2:0] {S3A = 1, S3B = 3, S3C = 0, S3D = 5} t3; t3 s3, n3;
  always_comb begin n3 = s3; case (s3) S3A: if (-(($signed(e) >= g[27:5]))) n3 = S3B; S3B: if (((f * c[1:1]) == (d ^ c))) n3 = S3C; default: n3 = S3A; endcase end
  always_ff @(negedge clk or negedge rst_n) if (!rst_n) s3 <= S3B; else s3 <= n3;
  always_ff @(posedge clk) q3 <= s3 == S3D ? ((e[6:5] < a) ? (c[2:2] << 3) : (c ? c : g)) : s3;
endmodule

// piece gcom
module case_999510007_u1_s #(parameter W = 4)(input [W-1:0] p, input s, output reg [W-1:0] y); always @* if (s) y = p; endmodule
module case_999510007_u1(input clk, input [19:0] a, input [19:0] b, input [19:0] c, input [3:0] s, output [19:0] o, output [179:0] z);
  wire [19:0] w1;
  reg [19:0] q2;
  reg [19:0] t3;
  reg [19:0] t4;
  integer i4;
  reg [19:0] q5;
  reg [19:0] q6;
  reg [19:0] t7;
  reg [19:0] t8;
  integer i8;
  reg [19:0] q9;
  reg [19:0] q10;
  reg [19:0] t11;
  reg [19:0] t12;
  integer i12;
  always @* begin q2 = 20'd724367; t3 = (a + (~a)); t4[s[0:0]] = s[2]; {q2[0], q2[19:1]} = ({c[3:0], c[19:4]} | (c ^ b)); if (!s[3]) begin q2[s[0:0]] = (c >= a); q2 = {t3[8:0], t3[19:9]}; if (s[3]) begin {t4[0], t4[19:1]} = (w1[10] ? 20'd218939 : (c ^ c)); {t4[0], t3[19:1]} = (b << s[2:0]); end end else begin q2 = (t4 >> s[2:1]); t4 = t4; end end
  always @* begin q5 = {w1[9:0], w1[19:10]}; q6 = (((|a) ? c : b) | {c[15:0], c[19:16]}); t8 = ((~b) | (c + c)); {q6[0], q6[19:1]} = {q2[4:0], q2[19:5]}; if ((w1 < q2)) begin if (b[14]) begin t8[18:18] = (20'd324710 << s[2:1]); {q6[0], q6[19:1]} = (~(w1 | a)); t8 = ((t8 - 20'd334986) >> s[2:0]); end if (s[1]) begin t7 = (((t7 - b) >> s[1:0]) ^ a); {t8[0], t8[19:1]} = ({b[9:0], b[19:10]} | (q5 & w1)); end case (s[1:0]) 0: begin {t7[0], q6[19:1]} = t8; {q5[0], q5[19:1]} = ((q6 - w1) & (q5 | a)); end 1, 3: begin {q5[0], q6[19:1]} = a; t7[s[1:0]] = s[0]; end endcase end else begin if ((t8 < q2)) begin t8 = 20'd804357; q5 = (((b >> s[2:0]) >> s[1:0]) + ((b - q5) >> s[2:1])); t8 = b; end else begin {t8[0], q5[19:1]} = (c | (~a)); {q5[0], q5[19:1]} = {c[17:0], c[19:18]}; {t8[0], q6[19:1]} = {c[17:0], c[19:18]}; end for (i8 = 0; i8 < 20; i8 = i8 + 1) t7[i8] = b[(i8+1)%20] ^ s[0]; end t7 = t7; end
  case_999510007_u1_s #(.W(20)) u1(.p((~(c ^ a))), .s(s[1]), .y(w1));
  always @* begin q9 = ((a >> s[2:1]) | ((|a) ? q2 : w1)); q10 = 20'd1022567; t11 = {c[11:0], c[19:12]}; t12 = b; t12 = {q6[4:0], q6[19:5]}; t11 = 20'd727902; q10[s[0:0]] = (t12 < a); if ((w1 < b)) begin t11[18:17] = q6; if (t11[4]) begin q9 = (((q10 << s[2:1]) ^ (s[2] ? w1 : q6)) >> s[2:0]); {q9[0], t11[19:1]} = ((a - c) ^ (w1[1] ? t12 : a)); end else begin {t11[0], t12[19:1]} = (20'd930420 + q2); t12 = ((t12[0] ? q5 : (q10 - b)) | (b[17] ? q9 : 20'd276482)); q10 = (s[1] ? (~(~q5)) : 20'd295001); end q9[18:10] = q5; end case (s[1:0]) 0: begin if ((|a)) begin {q9[0], t11[19:1]} = (w1 & {a[8:0], a[19:9]}); {t12[0], q9[19:1]} = ((b & c) + (a ^ a)); {t12[0], q9[19:1]} = q10; end else begin q9[15:3] = w1; t11[7:7] = (s[2] ? (~q2) : t12); q10[s[0:0]] = s[3]; end t11[18:8] = ({c[18:0], c[19:19]} | 20'd723946); end 1, 3: begin for (i12 = 0; i12 < 3; i12 = i12 + 1) t11[i12] = a[(i12+9)%20] ^ (q2 >= q9); for (i12 = 0; i12 < 20; i12 = i12 + 1) q10[i12] = w1[(i12+19)%20] ^ (|q9); end default: begin {t11[0], t12[19:1]} = (t12 | (a | b)); t11[s[0:0]] = s[3]; end endcase end
  assign o = a ^ b ^ c ^ w1 ^ q2 ^ q5 ^ q6 ^ q9 ^ q10; assign z = {a, b, c, w1, q2, q5, q6, q9, q10};
endmodule

module case_999510007(input clk, input clk2, input rst_n, input en, input [15:0] d, input [7:0] e, output [309:0] o);
  reg half = 0; always @(posedge clk) half <= ~half;
  reg open2 = 0; always @(negedge clk) open2 <= en; wire gate2 = clk | ~open2;
  wire [23:0] bus0 = {d, e};
  wire [32:0] w0_q0;
  wire [7:0] w0_q1;
  wire [11:0] w0_q2;
  wire [32:0] w0_q3;
  case_999510007_u0 u0(.clk(clk2), .rst(~rst_n), .rst_n(rst_n), .a(bus0[5:5]), .b(bus0[20:17]), .c(bus0[17:14]), .d(bus0[15:8]), .e(bus0[10:3]), .f(bus0[15:3]), .g(bus0[23:0]), .q0(w0_q0), .q1(w0_q1), .q2(w0_q2), .q3(w0_q3));
  wire [109:0] bus1 = {w0_q0, w0_q1, w0_q2, w0_q3, bus0};
  wire [19:0] w1_o;
  wire [179:0] w1_z;
  case_999510007_u1 u1(.clk(clk2), .a(bus1[50:31] ^ {d, e}), .b(bus1[107:88]), .c(bus1[44:25]), .s(bus1[107:104]), .o(w1_o), .z(w1_z));
  assign o = {w1_o, w1_z, bus1};
endmodule
