// piece garr
module case_999530299_u0(input clk, input rst, input [3:0] we, input [1:0] a, input [1:0] b, input [15:0] d, input [15:0] e, output [15:0] q, output [15:0] p, output reg [15:0] t, output [15:0] x);
  reg [15:0] m0 [0:2];
  reg [15:0] m1 [0:2];
  integer i, j;
  always @(posedge clk or posedge rst) begin if (rst) for (j = 0; j < 3; j = j + 1) m0[j][4:0] <= 0; else begin if (we[2]) m0[a][4:0] <= e[4:0]; end end
  always @(posedge clk or posedge rst) begin if (rst) for (j = 0; j < 3; j = j + 1) m0[j][15:5] <= j; else begin if (we[1]) m0[b][15:5] <= e[15:5]; for (i = 0; i < 3; i = i + 1) if (we[i%4]) m0[i][15:5] <= e[15:5]; end end
  always @(posedge clk or posedge rst) begin if (rst) for (j = 0; j < 3; j = j + 1) m0[j][13:0] <= j; else begin if (we[2]) m0[b][13:0] <= ~e[13:0]; end end
  always @(posedge clk or posedge rst) begin if (rst) for (j = 0; j < 3; j = j + 1) m0[j][14:14] <= 0; else begin if (we[0]) m0[1][14:14] <= m1[a][14:14]; if (we[0]) m0[(a+2'd1)][14:14] <= e[14:14]; if (we[3]) m0[a][14:14] <= m0[(a+2'd1)][14:14]; end end
  always @(posedge clk or posedge rst) begin if (rst) for (j = 0; j < 3; j = j + 1) m0[j][15:15] <= 0; else begin if (we[0]) m0[(a+2'd1)][15:15] <= m0[1][15:15]; if (d[0]) begin m0[b][15:15] <= m1[a^b][15:15]; m0[2][15:15] <= (d[15:15]^e[15:15]); end end end
  always @(posedge clk) begin for (i = 0; i < 3; i = i + 1) if (we[i%4]) m1[i][4:0] <= m0[0][4:0]; if (we[0]) m1[(a+2'd1)][4:0] <= (d[4:0]^e[4:0]); end
  always @(posedge clk) begin for (i = 0; i < 3; i = i + 1) if (we[i%4]) m1[i][5:5] <= m1[a][5:5]; if (we[2]) m1[a][5:5] <= (d[5:5]^e[5:5]); end
  always @(posedge clk) begin for (i = 0; i < 3; i = i + 1) if (we[i%4]) m1[i][11:6] <= e[11:6]; end
  always @(posedge clk) begin if (we[3]) m1[b][12 +: 2] <= d[13:12]; end
  assign q = m1[0]; assign p = m0[(a+2'd1)] ^ m1[a];
  always @(posedge clk) t <= m0[a^b];
  assign x = (m0[0] << 0) ^ (m0[1] << 1) ^ (m0[2] << 2) ^ (m1[0] << 0) ^ (m1[1] << 1) ^ (m1[2] << 2);
endmodule

// piece garr
module case_999530299_u1(input clk, input rst, input [3:0] we, input [1:0] a, input [1:0] b, input [23:0] d, input [23:0] e, output [23:0] q, output [23:0] p, output reg [23:0] t, output [23:0] x);
  reg [23:0] m0 [0:2];
  reg [23:0] m1 [0:2];
  integer i, j;
  always @(posedge clk) begin case (we[1:0]) 0: m0[a][23:0] <= m1[b][23:0]; 1, 2: m0[b][23:0] <= e[23:0]; default: ; endcase end
  always @(posedge clk) begin if (we[2]) m1[a][23:0] <= (d[23:0]^e[23:0]); if (we[2]) m1[a][0 +: 5] <= m1[2][4:0]; end
  assign q = m0[a^b]; assign p = m1[b] ^ m0[(a+2'd1)];
  always @(posedge clk) t <= m0[1];
  assign x = (m0[0] << 0) ^ (m0[1] << 1) ^ (m0[2] << 2) ^ (m1[0] << 0) ^ (m1[1] << 1) ^ (m1[2] << 2);
endmodule

module case_999530299(input clk, input clk2, input rst_n, input en, input [15:0] d, input [7:0] e, output [15:0] o_w0_q, output [15:0] o_w0_p, output [15:0] o_w0_t, output [15:0] o_w0_x, output [23:0] o_w1_q, output [23:0] o_w1_p, output [23:0] o_w1_t, output [23:0] o_w1_x);
  wire [23:0] bus0 = {d, e};
  wire [15:0] w0_q;
  wire [15:0] w0_p;
  wire [15:0] w0_t;
  wire [15:0] w0_x;
  case_999530299_u0 u0(.clk(clk), .rst(~rst_n), .we(bus0[7:4] ^ {d, e}), .a(bus0[13:12] ^ {d, e}), .b(bus0[18:17] ^ {d, e}), .d(bus0[21:6] ^ {d, e}), .e(bus0[15:0] ^ {d, e}), .q(w0_q), .p(w0_p), .t(w0_t), .x(w0_x));
  wire some0 = w0_q[0];
  wire [87:0] bus1 = {w0_q, w0_p, w0_t, w0_x, bus0};
  wire [23:0] w1_q;
  wire [23:0] w1_p;
  wire [23:0] w1_t;
  wire [23:0] w1_x;
  case_999530299_u1 u1(.clk(some0), .rst(~rst_n), .we(bus1[74:71] ^ {d, e}), .a(bus1[29:28] ^ {d, e}), .b(bus1[68:67]), .d(bus1[48:25]), .e(bus1[81:58]), .q(w1_q), .p(w1_p), .t(w1_t), .x(w1_x));
  wire some1 = w1_q[0];
  assign o_w0_q = w0_q;
  assign o_w0_p = w0_p;
  assign o_w0_t = w0_t;
  assign o_w0_x = w0_x;
  assign o_w1_q = w1_q;
  assign o_w1_p = w1_p;
  assign o_w1_t = w1_t;
  assign o_w1_x = w1_x;
endmodule
