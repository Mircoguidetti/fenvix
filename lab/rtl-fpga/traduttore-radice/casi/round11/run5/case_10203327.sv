module case_10203327_u0_p2 #(parameter N = 4, parameter [3:0] K = 1) (input clk, input [7:0] x, output reg [N-1:0] o);
  reg [N-1:0] t = K;
  generate if (N > 6) begin : g always @(negedge clk) t <= t + x; end else begin : g always @(posedge clk) t <= t - x[3:0]; end endgenerate
  always @(posedge clk) o <= t ^ x;
endmodule
module case_10203327_u0_p3 #(parameter N = 4, parameter [3:0] K = 1) (input clk, input [7:0] x, output reg [N-1:0] o);
  reg signed [N-1:0] t = K;
  generate if (N > 4) begin : g always @(posedge clk) t <= t + x; end else begin : g always @(posedge clk) t <= t - x[3:0]; end endgenerate
  always @(posedge clk) o <= t ^ x;
endmodule
module case_10203327_u0(input clk, input rst, input rst_n, input [0:0] a, input [3:0] b, input signed [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [31:0] g, output reg signed [19:0] q0, output reg [11:0] q1, output reg signed [2:0] q2, output reg signed [32:0] q3); // verilator no_inline_module

  genvar i0; wire [5:0] v0; generate for (i0 = 0; i0 < 3; i0 = i0 + 1) begin : g0
    reg [1:0] r; always @(posedge clk) if (d[i0]) r <= e[i0 +: 3] - r;
    end endgenerate
  always @(posedge clk) q0 <= {g0[2].r, g0[1].r, g0[0].r};
  wire [0:0] h1; wire signed [19:0] l1; assign {h1, l1} = {e, b};
  always @(posedge clk) q1 <= h1 * l1;
  wire [10:0] y2; wire [7:0] z2; case_10203327_u0_p2 #(.N(11)) a2 (clk, d, y2); case_10203327_u0_p2 #(.N(8), .K(15)) b2 (.clk(clk), .x(e), .o(z2));
  always @(posedge clk) q2 <= y2 - z2;
  wire [4:0] y3; wire [1:0] z3; case_10203327_u0_p3 #(.N(5)) a3 (clk, d, y3); case_10203327_u0_p3 #(.N(2), .K(20)) b3 (.clk(clk), .x(e), .o(z3));
  always @(posedge clk) q3 <= y3 - z3;
endmodule

module case_10203327_u1(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [41:0] o, output [2:0] p);
  reg [5:0] q1 = 6'h2a;
  always @(posedge clk or negedge rst_n) if (!rst_n) q1 <= 6'd63; else if (!rst_n) q1 <= 6'h2a; else if (sel) q1 <= e; else q1 <= (en ? q1 : e);
  reg [5:0] l2; always @* if (!clk) l2 = (e + 6'h2a);
  reg [5:0] q3;
  always @(posedge clk2) if (sel) q3 <= (q3 ^ e); else q3 <= (sel ? q3 : l2);
  reg [5:0] l4; always @* if (!en) l4 = (q3 + d);
  reg f5 = 1; always @(posedge clk2 or negedge rst_n) if (!rst_n) f5 <= 0; else f5 <= e[4];
  reg [5:0] l6; always @* if (clk) l6 = q3;
  reg [5:0] q7;
  always_ff @(posedge clk2 iff sel) if (en) q7 <= (q7 | q3);
  reg hold9; always_latch if (clk2) hold9 = f5; wire gclk8 = clk2 | hold9;
  reg [5:0] q10;
  always @(posedge clk2) if (!rst_n) q10 <= 6'd0; else if ((f5 & f5)) q10 <= q10;
  assign o = {q1, l2, q3, l4, l6, q7, q10}; assign p = {en, sel, f5};
endmodule

module case_10203327_u2(input clk, input rst, input rst_n, input [0:0] a, input [3:0] b, input signed [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [31:0] g, output reg [2:0] q0, output reg signed [7:0] q1, output reg [2:0] q2, output reg signed [2:0] q3);
  reg signed [16:0] x0, y0; always @(posedge clk) begin x0 = ((c[0:0] >> 2) ? g : (f[4:4] * 4'd14)); if ((!(4) >> 1)) x0[1:0] = ((g | x0) == (b + e)); y0 = x0 + ((x0 | {b, b}) == (x0 != x0)); q0 <= y0 - x0; end
  always @(posedge clk) priority casez (b[2:0]) 3'd4: q1 <= d[5:5]; 3'b?0?: q1 <= ((g < c) * (b * c)); 3'b01?: q1 <= ~((2 >= a)); default: q1 <= ((d >> 1) >>> 1); endcase
  reg [15:0] r2 = 16'd42517;
  always @(negedge clk) if (rst) r2 <= 16'd45556; else begin r2[7:0] <= g[20:20]; if (a) r2[15:8] <= ((-4 << 2) ? (g + {e, b}) : d); end
  always @(posedge clk) q2 <= r2;
  reg signed [4:0] x3, y3; always @(posedge clk) begin x3 = (^(b) + |(2)); if ((~(g) ^ (f ? b[3:2] : b))) x3[1:0] = (b[3:3] >= x3); y3 = x3 ^ &(x3); q3 <= y3 - x3; end
endmodule

module case_10203327_u3(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [29:0] o, output [2:0] p); // verilator no_inline_module

  reg hold2; always @* if (!clk) hold2 = (e[3] | en); wire gclk1 = clk & hold2;
  reg [5:0] q3;
  always_ff @(posedge clk iff (~sel)) q3 <= d;
  reg hold5; always @* if (!clk) hold5 = sel; wire gclk4 = clk & hold5;
  reg [5:0] q6 = 6'd63;
  always @(posedge clk) if ((~en)) q6 <= q6;
  reg [5:0] l7; always @* if (clk & en) l7 = (q6 ^ 6'h2a);
  reg hold9; always @* if (!clk) hold9 = e[0]; wire gclk8 = clk & hold9;
  reg [1:0] r10_s; always @(posedge clk or negedge rst_n) if (!rst_n) r10_s <= 0; else r10_s <= {r10_s[0], 1'b1}; wire r10 = r10_s[1];
  reg hold12; always_latch if (clk) hold12 = sel; wire gclk11 = clk | hold12;
  reg [5:0] s13; always @(d) s13 = d + e;
  reg div14 = 0; always @(posedge clk or negedge rst_n) if (!rst_n) div14 <= 0; else div14 <= ~div14;
  reg [5:0] q15;
  always @(posedge clk or negedge rst_n) if (!rst_n) q15 <= 6'h2a; else if (en) q15 <= (q15 & 6'h2a);
  assign o = {q3, q6, l7, s13, q15}; assign p = {en, sel, div14};
endmodule

module case_10203327(input clk, input clk2, input rst_n, input en, input [15:0] d, input [7:0] e, output [186:0] o);
  reg half = 0; always @(posedge clk) half <= ~half;
  reg open; always @* if (!clk) open = en; wire gate = clk & open;
  wire [23:0] bus0 = {d, e};
  wire [19:0] w0_q0;
  wire [11:0] w0_q1;
  wire [2:0] w0_q2;
  wire [32:0] w0_q3;
  case_10203327_u0 u0(.clk(clk), .rst(~rst_n), .rst_n(rst_n), .a(bus0[21:21]), .b(bus0[6:3]), .c(bus0[8:5]), .d(bus0[12:5]), .e(bus0[16:9]), .f(bus0[17:5]), .g(bus0[23:0]), .q0(w0_q0), .q1(w0_q1), .q2(w0_q2), .q3(w0_q3));
  wire [91:0] bus1 = {w0_q0, w0_q1, w0_q2, w0_q3, bus0};
  wire [41:0] w1_o;
  wire [2:0] w1_p;
  case_10203327_u1 u1(.clk(clk), .clk2(gate), .rst_n(rst_n), .en(bus1[8:8] ^ {d, e}), .sel(bus1[57:57]), .d(bus1[61:56] ^ {d, e}), .e(bus1[73:68]), .o(w1_o), .p(w1_p));
  wire [136:0] bus2 = {w1_o, w1_p, bus1};
  wire [2:0] w2_q0;
  wire [7:0] w2_q1;
  wire [2:0] w2_q2;
  wire [2:0] w2_q3;
  case_10203327_u2 u2(.clk(clk), .rst(~rst_n), .rst_n(rst_n), .a(bus2[99:99]), .b(bus2[95:92] ^ {d, e}), .c(bus2[9:6] ^ {d, e}), .d(bus2[77:70]), .e(bus2[16:9]), .f(bus2[129:117]), .g(bus2[83:52]), .q0(w2_q0), .q1(w2_q1), .q2(w2_q2), .q3(w2_q3));
  wire [153:0] bus3 = {w2_q0, w2_q1, w2_q2, w2_q3, bus2};
  wire [29:0] w3_o;
  wire [2:0] w3_p;
  case_10203327_u3 u3(.clk(clk), .clk2(gate), .rst_n(rst_n), .en(bus3[87:87] ^ {d, e}), .sel(bus3[70:70]), .d(bus3[44:39] ^ {d, e}), .e(bus3[115:110]), .o(w3_o), .p(w3_p));
  wire some3 = w3_o[0];
  assign o = {w3_o, w3_p, bus3};
endmodule
