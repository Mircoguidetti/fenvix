module case_20204937_u0(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [17:0] o, output [5:0] p);
  reg f1 = 0; always @(posedge clk or negedge rst_n) if (!rst_n) f1 <= 0; else f1 <= (~sel);
  reg [5:0] q2;
  always @(negedge clk) if (!rst_n) q2 <= 6'd5; else q2 <= (e | e);
  wire b3 = (q2[1] | en);
  wire r4 = rst_n & f1;
  reg [1:0] r5_s; always @(posedge clk or negedge r4) if (!r4) r5_s <= 0; else r5_s <= {r5_s[0], 1'b1}; wire r5 = r5_s[1];
  wire b6 = e[5];
  reg [5:0] l7; always_latch if (clk) l7 = d;
  reg f8 = 1; always @(posedge clk2) f8 <= sel;
  reg [5:0] q9;
  always @(posedge clk) if (!rst_n) q9 <= 6'd63; else if (f8) q9 <= (e | 6'h2a);
  assign o = {q2, l7, q9}; assign p = {en, sel, f1, b3, b6, f8};
endmodule

module case_20204937_u1(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [29:0] o, output [1:0] p); // verilator no_inline_module

  reg [5:0] l1; always_latch if (sel & (~en)) l1 = d;
  wire [5:0] w2 = d;
  reg [1:0] r3_s; always @(posedge clk or negedge rst_n) if (!rst_n) r3_s <= 0; else r3_s <= {r3_s[0], 1'b1}; wire r3 = r3_s[1];
  wire mclk4 = en ? clk2 : clk;
  wire r5 = rst_n | en;
  wire [5:0] w6 = l1;
  reg [5:0] q7 = 6'd63;
  always @(posedge clk or negedge rst_n) if (!rst_n) q7 <= w6; else if (en) q7 <= (q7 ^ 6'd63);
  reg [5:0] q8 = 6'd63;
  always @(posedge clk2) q8 <= q7;
  assign o = {l1, w2, w6, q7, q8}; assign p = {en, sel};
endmodule

module case_20204937(input clk, input clk2, input rst_n, input en, input [15:0] d, input [7:0] e, output [79:0] o);
  reg [1:0] late; always @(posedge clk or negedge rst_n) if (!rst_n) late <= 0; else late <= {late[0], 1'b1};
  wire [23:0] bus0 = {d, e};
  wire [17:0] w0_o;
  wire [5:0] w0_p;
  case_20204937_u0 u0(.clk(clk), .clk2(clk2), .rst_n(late[1]), .en(bus0[20:20] ^ {d, e}), .sel(bus0[13:13]), .d(bus0[11:6]), .e(bus0[21:16]), .o(w0_o), .p(w0_p));
  wire some0 = w0_o[0];
  wire [47:0] bus1 = {w0_o, w0_p, bus0};
  wire [29:0] w1_o;
  wire [1:0] w1_p;
  case_20204937_u1 u1(.clk(clk), .clk2(clk2), .rst_n(late[1]), .en(bus1[39:39]), .sel(bus1[18:18]), .d(bus1[26:21]), .e(bus1[40:35]), .o(w1_o), .p(w1_p));
  wire some1 = w1_o[0];
  assign o = {w1_o, w1_p, bus1};
endmodule
