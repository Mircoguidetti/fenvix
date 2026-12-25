// piece garr
module case_999530373_u0(input clk, input rst, input [3:0] we, input [1:0] a, input [1:0] b, input [11:0] d, input [11:0] e, output [11:0] q, output [11:0] p, output reg [11:0] t, output [11:0] x);
  reg [11:0] m0 [0:2];
  reg [11:0] m1 [0:2];
  integer i, j;
  always @(posedge clk) begin if (rst) for (j = 0; j < 3; j = j + 1) m0[j][3:0] <= 0; else begin if (d[0]) begin m0[a][3:0] <= m0[a][3:0]; m0[a][3:0] <= d[3:0]; end if (we[1]) m0[(a+2'd1)][3:0] <= m0[a][3:0]; end end
  always @(posedge clk) begin if (rst) for (j = 0; j < 3; j = j + 1) m0[j][11:4] <= 0; else begin if (we[2]) m0[a^b][4 +: 5] <= m0[(a+2'd1)][8:4]; case (we[1:0]) 0: m0[0][11:4] <= d[11:4]; 1, 2: m0[a^b][11:4] <= d[11:4]; default: ; endcase end end
  always @(posedge clk) begin if (rst) for (j = 0; j < 3; j = j + 1) m0[j][2:0] <= 0; else begin for (i = 0; i < 3; i = i + 1) if (we[i%4]) m0[i][2:0] <= d[2:0]; if (we[0]) m0[1][0 +: 1] <= (d[0:0]^e[0:0]); end end
  always @(posedge clk) begin if (rst) for (j = 0; j < 3; j = j + 1) m0[j][5:3] <= j; else begin if (we[0]) m0[2][5:3] <= e[5:3]; end end
  always @(posedge clk) begin if (rst) for (j = 0; j < 3; j = j + 1) m0[j][6:6] <= 0; else begin for (i = 0; i < 3; i = i + 1) if (we[i%4]) m0[i][6:6] <= m1[a^b][6:6]; if (we[2]) m0[a][6:6] <= ~e[6:6]; if (we[3]) m0[a][6:6] <= e[6:6]; end end
  always @(posedge clk) begin if (rst) for (j = 0; j < 3; j = j + 1) m0[j][11:7] <= 0; else begin case (we[1:0]) 0: m0[b][11:7] <= m0[1][11:7]; 1, 2: m0[a][11:7] <= ~e[11:7]; default: ; endcase case (we[1:0]) 0: m0[(a+2'd1)][11:7] <= d[11:7]; 1, 2: m0[a^b][11:7] <= m1[a][11:7]; default: ; endcase end end
  always @(posedge clk or posedge rst) begin if (rst) for (j = 0; j < 3; j = j + 1) m1[j][8:0] <= '1; else begin for (i = 0; i < 3; i = i + 1) if (we[i%4]) m1[i][8:0] <= d[8:0]; if (we[2]) m1[b][8:0] <= m1[0][8:0]; end end
  always @(posedge clk or posedge rst) begin if (rst) for (j = 0; j < 3; j = j + 1) m1[j][11:9] <= 0; else begin if (we[2]) m1[a^b][9 +: 1] <= e[9:9]; end end
  assign q = m1[1]; assign p = m1[b] ^ m1[a];
  always @(posedge clk) t <= m1[b];
  assign x = (m0[0] << 0) ^ (m0[1] << 1) ^ (m0[2] << 2) ^ (m1[0] << 0) ^ (m1[1] << 1) ^ (m1[2] << 2);
endmodule

module case_999530373(input clk, input clk2, input rst_n, input en, input [15:0] d, input [7:0] e, output [11:0] o_w0_q, output [11:0] o_w0_p, output [11:0] o_w0_t, output [11:0] o_w0_x, output [11:0] o_w1_q, output [11:0] o_w1_p, output [11:0] o_w1_t, output [11:0] o_w1_x);
  reg open2 = 0; always @(negedge clk) open2 <= en; wire gate2 = clk & open2;
  reg [1:0] late; always @(posedge clk or negedge rst_n) if (!rst_n) late <= 0; else late <= {late[0], 1'b1};
  wire [23:0] bus0 = {d, e};
  wire [11:0] w0_q;
  wire [11:0] w0_p;
  wire [11:0] w0_t;
  wire [11:0] w0_x;
  case_999530373_u0 u0(.clk(clk), .rst(~rst_n), .we(bus0[3:0]), .a(bus0[19:18] ^ {d, e}), .b(bus0[5:4]), .d(bus0[16:5]), .e(bus0[16:5]), .q(w0_q), .p(w0_p), .t(w0_t), .x(w0_x));
  wire [71:0] bus1 = {w0_q, w0_p, w0_t, w0_x, bus0};
  wire [11:0] w1_q;
  wire [11:0] w1_p;
  wire [11:0] w1_t;
  wire [11:0] w1_x;
  case_999530373_u0 u1(.clk(clk), .rst(~late[1]), .we(bus1[14:11]), .a(bus1[60:59]), .b(bus1[1:0] ^ {d, e}), .d(bus1[34:23] ^ {d, e}), .e(bus1[44:33] ^ {d, e}), .q(w1_q), .p(w1_p), .t(w1_t), .x(w1_x));
  assign o_w0_q = w0_q;
  assign o_w0_p = w0_p;
  assign o_w0_t = w0_t;
  assign o_w0_x = w0_x;
  assign o_w1_q = w1_q;
  assign o_w1_p = w1_p;
  assign o_w1_t = w1_t;
  assign o_w1_x = w1_x;
endmodule
