module case_10205393_u0(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [35:0] o, output [3:0] p);
  reg [5:0] mem1 [0:7]; wire [3:0] mem1_a = e; wire [3:0] mem1_b = (d & 6'd5);
  always @(posedge clk2) if (sel) mem1[mem1_a] <= e;
  always @(posedge clk) if ((en ^ (en | sel))) mem1[mem1_b] <= d;
  reg [5:0] rd2; always @(posedge clk2) rd2 <= mem1[mem1_b];
  reg [5:0] q3 = 6'd63;
  always @(posedge clk2 or negedge rst_n) if (!rst_n) q3 <= 6'd63; else q3 <= (q3 | d);
  reg f4 = 1; always @(posedge clk2) f4 <= en;
  wire b5 = f4;
  reg [5:0] q6;
  always @(posedge clk or negedge rst_n) if (!rst_n) q6 <= rd2; else q6 <= rd2;
  reg [5:0] q7 = 6'h2a;
  always @(negedge clk2 or negedge rst_n) if (!rst_n) q7 <= 6'h2a; else if ((rd2[3] ^ f4)) q7 <= (f4 ? q7 : d);
  wire mclk8 = sel ? clk : clk2;
  reg [5:0] q9;
  always @(posedge clk) q9 <= (d[3] ? q9 : q3);
  wire mclk10 = b5 ? clk2 : clk2;
  reg [5:0] q11;
  always @(posedge clk2) if ((~f4)) q11 <= (en ? q9 : q7); else q11 <= (q11 & 6'd5);
  assign o = {rd2, q3, q6, q7, q9, q11}; assign p = {en, sel, f4, b5};
endmodule

module case_10205393_u1_p0 #(parameter N = 4, parameter [3:0] K = 1) (input clk, input [7:0] x, output reg [N-1:0] o);
  reg [N-1:0] t = K;
  generate if (N > 4) begin : g always @(posedge clk) t <= t + x; end else begin : g always @(posedge clk) t <= t - x[3:0]; end endgenerate
  always @(posedge clk) o <= t + K;
endmodule
module case_10205393_u1_c3 #(parameter P = 2, parameter W = 3) (input clk, input signed [W-1:0] x, input signed [32:0] y, output reg [1:0] o);
  always @(negedge clk) o <= x + P;
endmodule
module case_10205393_u1(input clk, input rst, input rst_n, input [0:0] a, input [3:0] b, input signed [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [31:0] g, output reg [32:0] q0, output reg [11:0] q1, output reg [7:0] q2, output reg signed [19:0] q3);
  wire [1:0] y0; wire [7:0] z0; case_10205393_u1_p0 #(.N(2)) a0 (clk, d, y0); case_10205393_u1_p0 #(.N(8), .K(9)) b0 (.clk(clk), .x(e), .o(z0));
  always @(posedge clk) q0 <= y0 - z0;
  function automatic [7:0] f1(input [4:0] x, input signed [3:0] y); reg signed [2:0] t; begin t = y; case (y[1:0]) 0: t = -x; 1: t = y; default: ; endcase if (t[1]) f1 = t; else f1 = t >>> 1; end endfunction
  always @(posedge clk) q1 <= f1((&({d, b}) >> 5), c) - 1;
  reg [3:0] r2;
  always @(posedge clk) if (rst) r2 <= 4'd2; else r2 <= (a ^ (1 >= r2));
  always @(posedge clk) q2 <= r2;
  wire [6:0] w3; case_10205393_u1_c3 #(.P(-3)) u3 (.clk(clk), .x(!((a >> 3))), .y(((f[10:9] * f) < g)), .o(w3));
  always @(posedge clk) q3 <= w3;
endmodule

module case_10205393_u2(input clk, input [0:0] i1u, input signed [0:0] i1s, input [1:0] i2u, input signed [1:0] i2s, input [2:0] i3u, input signed [2:0] i3s, input [3:0] i4u, input signed [3:0] i4s, input [4:0] i5u, input signed [4:0] i5s, input [5:0] i6u, input signed [5:0] i6s, input [6:0] i7u, input signed [6:0] i7s, input [8:0] i9u, input signed [8:0] i9s, input [11:0] i12u, input signed [11:0] i12s, input [15:0] i16u, input signed [15:0] i16s, input [30:0] i31u, input signed [30:0] i31s, input [31:0] i32u, input signed [31:0] i32s, input [32:0] i33u, input signed [32:0] i33s, output reg [31:0] q0, output reg signed [23:0] q1, output reg [23:0] q2, output reg signed [64:0] q3, output reg [7:0] q4, output reg signed [64:0] q5); // verilator no_inline_module

  typedef struct packed {logic signed [2:0] a; logic [4:0] b;} st;
  localparam signed [3:0] PS = -3; localparam [4:0] PU = 21; localparam PI = -7;
  st s; assign s = i9u; reg signed [5:0] m [0:3];
  function automatic signed [6:0] fs(input signed [4:0] x, input [3:0] y); fs = x - y; endfunction
  function automatic [8:0] fu(input [6:0] x, input signed [7:0] y); fu = x + y; endfunction
  function automatic signed [15:0] fm(input signed [2:0] x, input signed [9:0] y); fm = x * y; endfunction
  wire [2:0] w4 = m[2];
  reg [39:0] v5;
  always @(posedge clk) begin
    m[i2u] <= i6s;
    q0 <= (|((((m[3]) > (i4s)) / i7u)) - (unsigned'(i12u) && i3u));
    case (i6s) ((i3s[1] && i3s) < (i2u / i1s)): q1 <= (i3u[2:2] / &(i32u[28])); (((i16s & i6s)) || (((i33s) && (i6s)))), PI: q1 <= (i33s[0:0] ? (3'sd2 ** 7'd4) : (int'(i7s) + (i32u ? i16s : i1u))); default: q1 <= i31u; endcase
    if ((fu((i4s / $signed(5'she)), ((m[2]) <= (&(i2s)))) < $unsigned(((i12u <= i4u) | i6s)))) q2 <= (((((i3u >>> i3s) << 1)) ^ ((i12s * m[1]))) ? ((i3u < i4u) >= ((m[0] && i16u) % (i32u[14] / i32s))) : $signed((i6u[1:1] ^ i16s))); else q2 <= (byte'(shortint'({2{PS}})) + -(i12u));
    case (((i6u ^ i7s) | (((i31s) < (i16u)) ^ i1u))) i4u: q3 <= (i5s | ((i16u / i3u) < i3s)); i6u, 2'd2: q3 <= (i2s[0] <= (i2s ^ (i6s < 4'd6))); default: q3 <= (12'd2 ** 6'd0); endcase
    q4 <= w4;
    v5 = 3'((i16u[6] ? i1u : (m[3] ? m[0] : i31u))); v5 <<= i1u; q5 <= v5;
  end
endmodule

module case_10205393(input clk, input clk2, input rst_n, input en, input [15:0] d, input [7:0] e, output [427:0] o);
  reg open; always @* if (!clk) open = en; wire gate = clk & open;
  reg open2 = 0; always @(negedge clk) open2 <= en; wire gate2 = clk & open2;
  wire [23:0] bus0 = {d, e};
  wire [35:0] w0_o;
  wire [3:0] w0_p;
  case_10205393_u0 u0(.clk(clk), .clk2(gate2), .rst_n(rst_n), .en(bus0[17:17] ^ {d, e}), .sel(bus0[9:9]), .d(bus0[22:17]), .e(bus0[11:6] ^ {d, e}), .o(w0_o), .p(w0_p));
  wire [63:0] bus1 = {w0_o, w0_p, bus0};
  wire [32:0] w1_q0;
  wire [11:0] w1_q1;
  wire [7:0] w1_q2;
  wire [19:0] w1_q3;
  case_10205393_u1 u1(.clk(clk), .rst(~rst_n), .rst_n(rst_n), .a(bus1[61:61] ^ {d, e}), .b(bus1[47:44] ^ {d, e}), .c(bus1[13:10]), .d(bus1[14:7]), .e(bus1[22:15]), .f(bus1[59:47]), .g(bus1[38:7]), .q0(w1_q0), .q1(w1_q1), .q2(w1_q2), .q3(w1_q3));
  wire some1 = w1_q0[0];
  wire [136:0] bus2 = {w1_q0, w1_q1, w1_q2, w1_q3, bus1};
  wire [31:0] w2_q0;
  wire [23:0] w2_q1;
  wire [23:0] w2_q2;
  wire [64:0] w2_q3;
  wire [7:0] w2_q4;
  wire [64:0] w2_q5;
  case_10205393_u2 u2(.clk(gate), .i1u(bus2[117:117]), .i1s(bus2[93:93] ^ {d, e}), .i2u(bus2[25:24]), .i2s(bus2[88:87]), .i3u(bus2[33:31] ^ {d, e}), .i3s(bus2[26:24] ^ {d, e}), .i4u(bus2[80:77]), .i4s(bus2[6:3]), .i5u(bus2[72:68] ^ {d, e}), .i5s(bus2[128:124]), .i6u(bus2[42:37]), .i6s(bus2[85:80] ^ {d, e}), .i7u(bus2[30:24]), .i7s(bus2[39:33]), .i9u(bus2[38:30] ^ {d, e}), .i9s(bus2[51:43] ^ {d, e}), .i12u(bus2[27:16]), .i12s(bus2[76:65] ^ {d, e}), .i16u(bus2[43:28]), .i16s(bus2[130:115]), .i31u(bus2[112:82]), .i31s(bus2[55:25]), .i32u(bus2[113:82]), .i32s(bus2[48:17]), .i33u(bus2[115:83]), .i33s(bus2[116:84]), .q0(w2_q0), .q1(w2_q1), .q2(w2_q2), .q3(w2_q3), .q4(w2_q4), .q5(w2_q5));
  wire some2 = w2_q0[0];
  wire [354:0] bus3 = {w2_q0, w2_q1, w2_q2, w2_q3, w2_q4, w2_q5, bus2};
  wire [32:0] w3_q0;
  wire [11:0] w3_q1;
  wire [7:0] w3_q2;
  wire [19:0] w3_q3;
  case_10205393_u1 u3(.clk(some1), .rst(~rst_n), .rst_n(rst_n), .a(bus3[186:186]), .b(bus3[261:258]), .c(bus3[235:232]), .d(bus3[181:174]), .e(bus3[19:12] ^ {d, e}), .f(bus3[55:43] ^ {d, e}), .g(bus3[146:115]), .q0(w3_q0), .q1(w3_q1), .q2(w3_q2), .q3(w3_q3));
  wire some3 = w3_q0[0];
  assign o = {w3_q0, w3_q1, w3_q2, w3_q3, bus3};
endmodule
