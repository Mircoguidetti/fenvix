module case_10207995_u0(input clk, input rst, input rst_n, input [0:0] a, input [3:0] b, input signed [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [31:0] g, output reg signed [0:0] q0, output reg signed [7:0] q1, output reg [2:0] q2, output reg signed [7:0] q3);
  reg [4:0] x0, y0; always @(posedge clk) begin x0 = |(({d, b} != e)); if (a) x0[3:0] = $signed(b); y0 = x0 - ($signed(b) ? (4'd9 < f) : g[28:28]); q0 <= y0 >>> 2; end
  reg signed [7:0] m1 [7:0]; always @(posedge clk) begin if (1) m1[b[2:0]] <= f; q1 <= m1[b[2:0]]; end
  reg [17:0] m2 [0:7]; always @(posedge clk) begin if (d) m2[b[2:0]] <= |((b | e)); q2 <= m2[b[2:0]]; end
  reg [15:0] r3 = 16'd30478;
  always @(negedge clk or negedge rst_n) if (!rst_n) r3 <= 16'd65345; else r3 <= ((e[4:3] >= r3) + 5'sd4);
  always @(posedge clk) q3 <= r3;
endmodule

module case_10207995_u1(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [65:0] o, output [3:0] p);
  reg f1 = 0; always @(negedge clk) f1 <= (en & (~sel));
  reg [5:0] q2;
  always @(posedge clk2) if (e[5]) q2 <= (q2 | 6'h2a);
  reg [5:0] mem3 [0:7]; wire [3:0] mem3_a = (d ^ 6'd63); wire [3:0] mem3_b = (e + 6'd5);
  always @(posedge clk) if (e[3]) mem3[mem3_a] <= d;
  always @(posedge clk2) if ((~f1)) mem3[mem3_b] <= (q2 - 6'd63);
  reg [5:0] rd4; always @(posedge clk) rd4 <= mem3[mem3_b];
  reg [5:0] q5 = 6'd63;
  always @(posedge clk or negedge rst_n) if (!rst_n) q5 <= e; else q5 <= q5;
  reg [5:0] q6;
  always @(posedge clk or negedge rst_n) if (!rst_n) q6 <= 6'h2a; else if (f1) q6 <= (q5[1] ? d : d); else q6 <= (f1 ? d : rd4);
  reg [5:0] mem7 [0:3]; wire [3:0] mem7_a = (e | q5); wire [3:0] mem7_b = (e | 6'd5);
  always @(posedge clk) if (sel) mem7[mem7_a] <= (rd4 - rd4);
  always @(posedge clk2) if (en) mem7[mem7_b] <= (sel ? q6 : rd4);
  wire [5:0] rd8 = mem7[mem7_b];
  reg [5:0] q9;
  always @(posedge clk) if (f1) q9 <= (q2 + 6'h2a);
  reg f10; always @(posedge clk) f10 <= rd8[3];
  reg [5:0] q11;
  always @(posedge clk) q11 <= (q11 ^ q5);
  reg [5:0] q12;
  always @(posedge clk2) if (f10) q12 <= (q12 + rd8);
  reg [5:0] q13 = 6'd0;
  always @(posedge clk) if (!rst_n) q13 <= 6'd0; else q13 <= q13;
  reg [5:0] q14 = 6'h2a;
  always @(negedge clk) q14 <= (e[4] ? d : q13);
  reg [5:0] q15;
  always @(negedge clk2 or negedge rst_n) if (!rst_n) q15 <= 6'd5; else if (!rst_n) q15 <= 6'd0; else q15 <= q11;
  assign o = {q2, rd4, q5, q6, rd8, q9, q11, q12, q13, q14, q15}; assign p = {en, sel, f1, f10};
endmodule

module case_10207995_u2(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [35:0] o, output [3:0] p);
  reg div1 = 0; always @(posedge clk or negedge rst_n) if (!rst_n) div1 <= 0; else div1 <= ~div1;
  wire r2 = rst_n & (sel ^ div1);
  reg [5:0] s3; always @(e) s3 = e + e;
  reg hold5; always @* if (!clk) hold5 = e[0]; wire gclk4 = clk & hold5;
  reg f6 = 1; always @(negedge clk or negedge rst_n) if (!rst_n) f6 <= 1; else f6 <= div1;
  wire gclk7 = clk & div1;
  reg [5:0] mem9 [0:4]; wire [3:0] mem9_a = (f6 ? e : e); wire [3:0] mem9_b = (f6 ? e : d);
  always @(posedge clk) if ((~sel)) mem9[mem9_a] <= (d - d);
  wire [5:0] rd10 = mem9[mem9_b];
  wire mclk11 = en ? clk : ~gclk4;
  reg [5:0] mem12 [0:4]; wire [3:0] mem12_a = (s3 & s3); wire [3:0] mem12_b = (d - rd10);
  always @(posedge div1) if (d[4]) mem12[mem12_a] <= (div1 ? s3 : e);
  wire [5:0] rd13 = mem12[mem12_b];
  reg [5:0] l14; always_latch if (!clk) l14 = (rd13 + rd13);
  reg [5:0] l15; always_latch if (!r2) l15 = 6'd63; else if (clk) l15 = (rd10 | 6'd5);
  reg [5:0] q16;
  always @(posedge div1) if (!rst_n) q16 <= 6'h2a; else if ((~f6)) q16 <= (q16 & rd10);
  assign o = {s3, rd10, rd13, l14, l15, q16}; assign p = {en, sel, div1, f6};
endmodule

module case_10207995_u3(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [47:0] o, output [4:0] p);
  wire b1 = (sel | sel);
  reg [5:0] mem2 [0:7]; wire [3:0] mem2_a = (e & e); wire [3:0] mem2_b = (e ^ d);
  always @(posedge clk) if (e[0]) mem2[mem2_a] <= (d & d);
  reg [5:0] rd3; always @(posedge clk) rd3 <= mem2[mem2_b];
  reg [5:0] q4 = 6'd5;
  always @(posedge clk) if (d[1]) q4 <= (rd3[4] ? e : e);
  reg [5:0] q5;
  always @(posedge clk) q5 <= (q5 ^ d);
  reg [5:0] q6 = 6'd0;
  always @(posedge clk or negedge rst_n) if (!rst_n) q6 <= 6'd0; else if ((~en)) q6 <= (q4 | 6'h2a);
  reg div7; always @(posedge clk or negedge rst_n) if (!rst_n) div7 <= 0; else div7 <= ~div7;
  reg [5:0] q8;
  always @(posedge clk or negedge rst_n) if (!rst_n) q8 <= 6'd0; else q8 <= (q8 - 6'd0);
  reg hold10; always @(negedge clk) hold10 <= (q8[3] ^ (~en)); wire gclk9 = clk & hold10;
  wire r11 = rst_n | sel;
  wire mclk12 = en ? clk : clk;
  reg [5:0] q13;
  always @(posedge clk or negedge rst_n) if (!rst_n) q13 <= 6'h2a; else if (sel) q13 <= (en ? q13 : q8);
  reg f14; always @(posedge clk) f14 <= q6[1];
  reg [5:0] q15;
  always @(posedge clk or negedge r11) if (!r11) q15 <= 6'h2a; else if (en) q15 <= (q8 + 6'd0);
  reg [5:0] q16;
  always @(posedge mclk12 or negedge rst_n) if (!rst_n) q16 <= q15; else if ((~f14)) q16 <= (q5 + q13);
  assign o = {rd3, q4, q5, q6, q8, q13, q15, q16}; assign p = {en, sel, b1, div7, f14};
endmodule

module case_10207995(input clk, input clk2, input rst_n, input en, input [15:0] d, input [7:0] e, output [206:0] o);
  reg half = 0; always @(posedge clk) half <= ~half;
  reg open; always @* if (!clk) open = en; wire gate = clk & open;
  reg [1:0] late; always @(posedge clk or negedge rst_n) if (!rst_n) late <= 0; else late <= {late[0], 1'b1};
  wire [23:0] bus0 = {d, e};
  wire [0:0] w0_q0;
  wire [7:0] w0_q1;
  wire [2:0] w0_q2;
  wire [7:0] w0_q3;
  case_10207995_u0 u0(.clk(clk), .rst(~late[1]), .rst_n(rst_n), .a(bus0[13:13] ^ {d, e}), .b(bus0[17:14] ^ {d, e}), .c(bus0[6:3]), .d(bus0[9:2] ^ {d, e}), .e(bus0[10:3] ^ {d, e}), .f(bus0[13:1]), .g(bus0[23:0]), .q0(w0_q0), .q1(w0_q1), .q2(w0_q2), .q3(w0_q3));
  wire [43:0] bus1 = {w0_q0, w0_q1, w0_q2, w0_q3, bus0};
  wire [65:0] w1_o;
  wire [3:0] w1_p;
  case_10207995_u1 u1(.clk(clk), .clk2(clk2), .rst_n(rst_n), .en(bus1[18:18] ^ {d, e}), .sel(bus1[43:43]), .d(bus1[41:36]), .e(bus1[19:14] ^ {d, e}), .o(w1_o), .p(w1_p));
  wire [113:0] bus2 = {w1_o, w1_p, bus1};
  wire [35:0] w2_o;
  wire [3:0] w2_p;
  case_10207995_u2 u2(.clk(gate), .clk2(gate), .rst_n(bus2[20]), .en(bus2[76:76]), .sel(bus2[89:89] ^ {d, e}), .d(bus2[91:86] ^ {d, e}), .e(bus2[21:16]), .o(w2_o), .p(w2_p));
  wire [153:0] bus3 = {w2_o, w2_p, bus2};
  wire [47:0] w3_o;
  wire [4:0] w3_p;
  case_10207995_u3 u3(.clk(clk), .clk2(clk2), .rst_n(rst_n), .en(bus3[16:16] ^ {d, e}), .sel(bus3[137:137]), .d(bus3[37:32]), .e(bus3[145:140]), .o(w3_o), .p(w3_p));
  assign o = {w3_o, w3_p, bus3};
endmodule
