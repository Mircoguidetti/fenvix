module case_10208519_u0(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [29:0] o, output [4:0] p); // verilator no_inline_module

  reg f1; always @(posedge clk) f1 <= e[0];
  reg [5:0] q2;
  always @(posedge clk or negedge rst_n) if (!rst_n) q2 <= 6'h2a; else if (e[5]) q2 <= q2;
  reg f3 = 1; always @(posedge clk) f3 <= f1;
  reg hold5; always @(negedge clk) hold5 <= q2[0]; wire gclk4 = clk & hold5;
  wire mclk6 = en ? clk2 : ~clk;
  reg [5:0] q7 = 6'h2a;
  always @(posedge clk or negedge f1 or negedge rst_n) if (!f1) q7 <= 6'h2a; else if (!rst_n) q7 <= 6'h2a; else q7 <= (sel ? q7 : d);
  reg [5:0] q8;
  always @(posedge clk or negedge f1) if (!f1) q8 <= 6'd5; else if ((sel ^ (sel & e[1]))) q8 <= (f3 ? q7 : e);
  reg [5:0] mem9 [0:7]; wire [3:0] mem9_a = (q8 ^ q2); wire [3:0] mem9_b = (f3 ? q2 : d);
  always @(posedge clk2) if (en) mem9[mem9_a] <= q7;
  always @(posedge clk) if (en) mem9[mem9_b][2:0] <= (q2 | d);
  wire [5:0] rd10 = mem9[mem9_b];
  reg div11; always @(posedge clk or negedge f1) if (!f1) div11 <= 0; else div11 <= ~div11;
  reg [5:0] q12;
  always @(posedge clk or negedge f1) if (!f1) q12 <= 6'd63; else if (div11) q12 <= rd10;
  assign o = {q2, q7, q8, rd10, q12}; assign p = {en, sel, f1, f3, div11};
endmodule

module case_10208519_u1(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [35:0] o, output [6:0] p);
  reg [5:0] l1; always_latch if (!clk) l1 = (d - e);
  reg [5:0] q2;
  always @(posedge clk) q2 <= e;
  reg [5:0] q3;
  always @(negedge clk) if (sel) q3 <= (en ? q2 : q2);
  reg [5:0] s4; always @(l1) s4 = l1 & l1;
  reg div5; always @(posedge clk or negedge rst_n) if (!rst_n) div5 <= 0; else div5 <= ~div5;
  reg f6 = 0; always @(negedge clk or negedge rst_n) if (!rst_n) f6 <= 0; else f6 <= div5;
  reg [5:0] q7;
  always @(posedge clk) if ((f6 & sel)) q7 <= q7;
  reg [1:0] r8_s; always @(posedge clk or negedge rst_n) if (!rst_n) r8_s <= 0; else r8_s <= {r8_s[0], 1'b1}; wire r8 = r8_s[1];
  wire b9 = sel;
  reg div10 = 0; always @(posedge div5 or negedge r8) if (!r8) div10 <= 0; else div10 <= ~div10;
  reg hold12; always @(negedge div10) hold12 <= div5; wire gclk11 = div10 & hold12;
  reg f13 = 0; always @(posedge div10 or negedge r8) if (!r8) f13 <= 1; else f13 <= (b9 ^ f6);
  reg [5:0] q14;
  always @(posedge clk or negedge rst_n or negedge r8) if (!rst_n) q14 <= 6'd5; else if (!r8) q14 <= 6'd0; else if (div5) q14 <= (s4 | e);
  assign o = {l1, q2, q3, s4, q7, q14}; assign p = {en, sel, div5, f6, b9, div10, f13};
endmodule

module case_10208519_u2(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [35:0] o, output [5:0] p);
  reg [5:0] q1;
  always @(negedge clk) if (!rst_n) q1 <= 6'd63; else if (en) q1 <= (d | e);
  reg [5:0] q2;
  always @(posedge clk) q2 <= (q1 - q1);
  reg f3; always @(posedge clk or negedge rst_n) if (!rst_n) f3 <= 0; else f3 <= sel;
  reg [5:0] l4; always_latch if (!rst_n) l4 = 6'h2a; else if (!clk) l4 = (f3 ? q1 : q2);
  reg div5 = 0; always @(posedge f3 or negedge rst_n) if (!rst_n) div5 <= 0; else div5 <= ~div5;
  reg [5:0] l6; always_latch if (!sel) l6 = (l4 + 6'd5);
  reg [5:0] s7; always @(l4) s7 = l4 + l4;
  reg div8; always @(posedge clk or negedge rst_n) if (!rst_n) div8 <= 0; else div8 <= ~div8;
  wire mclk9 = sel ? clk : clk;
  wire b10 = div8;
  reg [5:0] q11;
  always @(posedge clk or negedge rst_n) if (!rst_n) q11 <= 6'h2a; else if (q1[1]) q11 <= (q11 - 6'd63); else q11 <= s7;
  assign o = {q1, q2, l4, l6, s7, q11}; assign p = {en, sel, f3, div5, div8, b10};
endmodule

module case_10208519(input clk, input clk2, input rst_n, input en, input [15:0] d, input [7:0] e, output [143:0] o);
  reg half = 0; always @(posedge clk) half <= ~half;
  reg open; always @* if (!clk) open = en; wire gate = clk & open;
  reg open2 = 0; always @(negedge clk) open2 <= en; wire gate2 = clk | ~open2;
  reg [1:0] late; always @(posedge clk or negedge rst_n) if (!rst_n) late <= 0; else late <= {late[0], 1'b1};
  wire [23:0] bus0 = {d, e};
  wire [29:0] w0_o;
  wire [4:0] w0_p;
  case_10208519_u0 u0(.clk(clk), .clk2(clk), .rst_n(rst_n), .en(bus0[20:20]), .sel(bus0[16:16]), .d(bus0[14:9]), .e(bus0[21:16] ^ {d, e}), .o(w0_o), .p(w0_p));
  wire [58:0] bus1 = {w0_o, w0_p, bus0};
  wire [35:0] w1_o;
  wire [6:0] w1_p;
  case_10208519_u1 u1(.clk(clk2), .clk2(gate), .rst_n(late[1]), .en(bus1[7:7]), .sel(bus1[17:17]), .d(bus1[29:24] ^ {d, e}), .e(bus1[34:29]), .o(w1_o), .p(w1_p));
  wire [101:0] bus2 = {w1_o, w1_p, bus1};
  wire [35:0] w2_o;
  wire [5:0] w2_p;
  case_10208519_u2 u2(.clk(half), .clk2(half), .rst_n(bus2[66]), .en(bus2[38:38] ^ {d, e}), .sel(bus2[93:93]), .d(bus2[89:84]), .e(bus2[62:57]), .o(w2_o), .p(w2_p));
  assign o = {w2_o, w2_p, bus2};
endmodule
