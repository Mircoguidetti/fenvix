module case_20014460_u0(input clk, input [0:0] i1u, input signed [0:0] i1s, input [1:0] i2u, input signed [1:0] i2s, input [2:0] i3u, input signed [2:0] i3s, input [3:0] i4u, input signed [3:0] i4s, input [4:0] i5u, input signed [4:0] i5s, input [5:0] i6u, input signed [5:0] i6s, input [6:0] i7u, input signed [6:0] i7s, input [8:0] i9u, input signed [8:0] i9s, input [11:0] i12u, input signed [11:0] i12s, input [15:0] i16u, input signed [15:0] i16s, input [30:0] i31u, input signed [30:0] i31s, input [31:0] i32u, input signed [31:0] i32s, input [32:0] i33u, input signed [32:0] i33s, output reg [23:0] q0, output reg [12:0] q1, output reg signed [31:0] q2, output reg [3:0] q3, output reg signed [7:0] q4, output reg signed [1:0] q5);
  typedef struct packed {logic signed [2:0] a; logic [4:0] b;} st;
  localparam signed [3:0] PS = -3; localparam [4:0] PU = 21; localparam PI = -7;
  st s; assign s = i9u; reg signed [5:0] m [0:3];
  function automatic signed [6:0] fs(input signed [4:0] x, input [3:0] y); fs = x - y; endfunction
  function automatic [8:0] fu(input [6:0] x, input signed [7:0] y); fu = x + y; endfunction
  function automatic signed [15:0] fm(input signed [2:0] x, input signed [9:0] y); fm = x * y; endfunction
  wire signed [10:0] w3 = PI;
  reg [39:0] v4;
  always @(posedge clk) begin
    m[i2u] <= i6s;
    if ((3'sh3 & (i6s <<< 1))) q0 <= +(i5u); else q0 <= i9u[5];
    q1 <= (((i2s | i6s) >> 4) <= ((i12s / PI) > ((i12u < i9u) | (i31s % i12s))));
    case (i4s) i16s[13:4]: q2 <= {2{9'(&(PI))}}; (i16u[15:15] === (i4s & i31u)), 3'd3: q2 <= (^(5'(i4u)) ? m[0] : 10); default: q2 <= fm(i32u[27:17], i7u); endcase
    q3 <= w3;
    v4 = {2{PS}}; v4 += i33s; q4 <= v4;
    q5 <= ((30 >> i33u[29:21]) >>> i33u);
  end
endmodule

module case_20014460_u1(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [23:0] o, output [4:0] p); // verilator no_inline_module

  reg f1 = 0; always @(posedge clk2) f1 <= en;
  reg f2 = 0; always @(posedge clk2 or negedge rst_n) if (!rst_n) f2 <= 0; else f2 <= f1;
  reg [5:0] l3; always @* if (sel) l3 = (e ^ 6'd0);
  reg [5:0] l4; always_latch if (!rst_n) l4 = 6'd0; else if (f1) l4 = e;
  reg [1:0] r5_s; always @(posedge clk2 or negedge rst_n) if (!rst_n) r5_s <= 0; else r5_s <= {r5_s[0], 1'b1}; wire r5 = r5_s[1];
  reg hold7; always_latch if (clk2) hold7 = f2; wire gclk6 = clk2 | hold7;
  reg [5:0] l8; always_latch if (!r5) l8 = 6'd63; else if (clk) l8 = (d | l3);
  wire mclk9 = sel ? clk : ~gclk6;
  reg f10 = 1; always @(posedge f2) f10 <= (~en);
  reg hold12; always @* if (!clk) hold12 = en; wire gclk11 = clk & hold12;
  reg [5:0] q13 = 6'd5;
  always @(posedge clk2) q13 <= (f10 ? q13 : l3);
  assign o = {l3, l4, l8, q13}; assign p = {en, sel, f1, f2, f10};
endmodule

module case_20014460_u2(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [41:0] o, output [5:0] p); // verilator no_inline_module

  reg [5:0] q1;
  always @(posedge clk or negedge rst_n) if (!rst_n) q1 <= d; else if (e[2]) q1 <= (e + d);
  wire b2 = en;
  reg div3; always @(posedge clk or negedge rst_n) if (!rst_n) div3 <= 0; else div3 <= ~div3;
  wire [5:0] w4 = (q1 + q1);
  reg div5; always @(posedge clk or negedge rst_n) if (!rst_n) div5 <= 0; else div5 <= ~div5;
  reg [5:0] mem6 [0:7]; wire [3:0] mem6_a = e; wire [3:0] mem6_b = w4;
  always @(posedge clk) if (div5) mem6[mem6_a] <= (q1 ^ q1);
  always @(posedge clk2) if (en) mem6[mem6_b][2:0] <= (e ^ 6'd0);
  reg [5:0] rd7; always @(posedge clk) rd7 <= mem6[mem6_b];
  reg f8 = 0; always @(posedge clk2 or negedge rst_n) if (!rst_n) f8 <= 0; else f8 <= e[4];
  reg [5:0] q9;
  always @(negedge clk2 or negedge rst_n) if (!rst_n) q9 <= 6'd5; else q9 <= d;
  reg [5:0] q10;
  always @(negedge clk) if (!rst_n) q10 <= 6'd63; else q10 <= q9;
  reg [5:0] mem11 [0:3]; wire [3:0] mem11_a = (q1 - 6'h2a); wire [3:0] mem11_b = (div3 ? rd7 : q1);
  always @(posedge clk2) if (div3) mem11[mem11_a] <= (sel ? q9 : q9);
  reg [5:0] rd12; always @(posedge div3) rd12 <= mem11[mem11_b];
  reg [5:0] q13;
  always @(posedge div3 or negedge rst_n) if (!rst_n) q13 <= 6'h2a; else q13 <= (rd7 - d);
  assign o = {q1, w4, rd7, q9, q10, rd12, q13}; assign p = {en, sel, b2, div3, div5, f8};
endmodule

module case_20014460(input clk, input clk2, input rst_n, input en, input [15:0] d, input [7:0] e, output [183:0] o);
  reg [1:0] late; always @(posedge clk or negedge rst_n) if (!rst_n) late <= 0; else late <= {late[0], 1'b1};
  wire [23:0] bus0 = {d, e};
  wire [23:0] w0_q0;
  wire [12:0] w0_q1;
  wire [31:0] w0_q2;
  wire [3:0] w0_q3;
  wire [7:0] w0_q4;
  wire [1:0] w0_q5;
  case_20014460_u0 u0(.clk(clk), .i1u(bus0[16:16]), .i1s(bus0[8:8]), .i2u(bus0[3:2]), .i2s(bus0[15:14]), .i3u(bus0[17:15] ^ {d, e}), .i3s(bus0[19:17] ^ {d, e}), .i4u(bus0[3:0]), .i4s(bus0[21:18] ^ {d, e}), .i5u(bus0[8:4] ^ {d, e}), .i5s(bus0[11:7]), .i6u(bus0[16:11] ^ {d, e}), .i6s(bus0[6:1]), .i7u(bus0[20:14] ^ {d, e}), .i7s(bus0[14:8]), .i9u(bus0[14:6]), .i9s(bus0[12:4]), .i12u(bus0[16:5] ^ {d, e}), .i12s(bus0[22:11]), .i16u(bus0[19:4]), .i16s(bus0[23:8] ^ {d, e}), .i31u(bus0[23:0]), .i31s(bus0[23:0]), .i32u(bus0[23:0]), .i32s(bus0[23:0]), .i33u(bus0[23:0]), .i33s(bus0[23:0]), .q0(w0_q0), .q1(w0_q1), .q2(w0_q2), .q3(w0_q3), .q4(w0_q4), .q5(w0_q5));
  wire some0 = w0_q0[0];
  wire [106:0] bus1 = {w0_q0, w0_q1, w0_q2, w0_q3, w0_q4, w0_q5, bus0};
  wire [23:0] w1_o;
  wire [4:0] w1_p;
  case_20014460_u1 u1(.clk(clk), .clk2(some0), .rst_n(late[1]), .en(bus1[45:45]), .sel(bus1[102:102]), .d(bus1[32:27]), .e(bus1[85:80]), .o(w1_o), .p(w1_p));
  wire [135:0] bus2 = {w1_o, w1_p, bus1};
  wire [41:0] w2_o;
  wire [5:0] w2_p;
  case_20014460_u2 u2(.clk(some0), .clk2(clk2), .rst_n(rst_n), .en(bus2[63:63]), .sel(bus2[18:18]), .d(bus2[63:58]), .e(bus2[91:86] ^ {d, e}), .o(w2_o), .p(w2_p));
  assign o = {w2_o, w2_p, bus2};
endmodule
