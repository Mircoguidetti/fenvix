// piece garr
module case_999530157_u0(input clk, input rst, input [3:0] we, input [2:0] a, input [2:0] b, input [39:0] d, input [39:0] e, output [39:0] q, output [39:0] p, output reg [39:0] t, output [39:0] x);
  reg [39:0] m0 [0:4];
  integer i, j;
  always @(posedge clk) begin if (rst) for (j = 0; j < 5; j = j + 1) m0[j][2:0] <= 0; else begin if (we[3]) m0[a^b][0 +: 1] <= m0[4][0:0]; end end
  always @(posedge clk) begin if (rst) for (j = 0; j < 5; j = j + 1) m0[j][3:3] <= j; else begin if (we[0]) m0[b][3:3] <= e[3:3]; for (i = 0; i < 5; i = i + 1) if (we[i%4]) m0[i][3:3] <= e[3:3]; for (i = 0; i < 5; i = i + 1) if (we[i%4]) m0[i][3:3] <= e[3:3]; end end
  always @(posedge clk) begin if (rst) for (j = 0; j < 5; j = j + 1) m0[j][4:4] <= '1; else begin case (we[1:0]) 0: m0[a^b][4:4] <= m0[a^b][4:4]; 1, 2: m0[3][4:4] <= m0[4][4:4]; default: ; endcase if (d[0]) begin m0[(a+3'd1)][4:4] <= e[4:4]; m0[3][4:4] <= m0[4][4:4]; end if (d[0]) begin m0[a][4:4] <= e[4:4]; m0[a][4:4] <= m0[0][4:4]; end end end
  always @(posedge clk) begin if (rst) for (j = 0; j < 5; j = j + 1) m0[j][39:5] <= '1; else begin for (i = 0; i < 5; i = i + 1) if (we[i%4]) m0[i][39:5] <= e[39:5]; end end
  assign q = m0[b]; assign p = m0[1] ^ m0[0];
  always @(posedge clk) t <= m0[4];
  assign x = (m0[0] << 0) ^ (m0[1] << 1) ^ (m0[2] << 2) ^ (m0[3] << 3) ^ (m0[4] << 4);
endmodule

module case_999530157(input clk, input clk2, input rst_n, input en, input [15:0] d, input [7:0] e, output [39:0] o_w0_q, output [39:0] o_w0_p, output [39:0] o_w0_t, output [39:0] o_w0_x, output [39:0] o_w1_q, output [39:0] o_w1_p, output [39:0] o_w1_t, output [39:0] o_w1_x);
  reg open; always @* if (!clk) open = en; wire gate = clk & open;
  wire [23:0] bus0 = {d, e};
  wire [39:0] w0_q;
  wire [39:0] w0_p;
  wire [39:0] w0_t;
  wire [39:0] w0_x;
  case_999530157_u0 u0(.clk(~clk), .rst(~rst_n), .we(bus0[14:11] ^ {d, e}), .a(bus0[8:6]), .b(bus0[19:17]), .d(bus0[23:0]), .e(bus0[23:0]), .q(w0_q), .p(w0_p), .t(w0_t), .x(w0_x));
  wire [183:0] bus1 = {w0_q, w0_p, w0_t, w0_x, bus0};
  wire [39:0] w1_q;
  wire [39:0] w1_p;
  wire [39:0] w1_t;
  wire [39:0] w1_x;
  case_999530157_u0 u1(.clk(gate), .rst(~rst_n), .we(bus1[128:125]), .a(bus1[83:81] ^ {d, e}), .b(bus1[34:32]), .d(bus1[143:104]), .e(bus1[87:48]), .q(w1_q), .p(w1_p), .t(w1_t), .x(w1_x));
  assign o_w0_q = w0_q;
  assign o_w0_p = w0_p;
  assign o_w0_t = w0_t;
  assign o_w0_x = w0_x;
  assign o_w1_q = w1_q;
  assign o_w1_p = w1_p;
  assign o_w1_t = w1_t;
  assign o_w1_x = w1_x;
endmodule
