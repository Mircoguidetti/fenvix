// piece garr
module case_999530543_u0(input clk, input rst, input [3:0] we, input [0:0] a, input [0:0] b, input [11:0] d, input [11:0] e, output [11:0] q, output [11:0] p, output reg [11:0] t, output [11:0] x);
  reg [11:0] m0 [0:1];
  reg [11:0] m1 [0:1];
  integer i, j;
  always @(posedge clk) begin if (we[3]) m0[0][0:0] <= ~e[0:0]; end
  always @(posedge clk) begin for (i = 0; i < 2; i = i + 1) if (we[i%4]) m0[i][7:1] <= m0[1][7:1]; for (i = 0; i < 2; i = i + 1) if (we[i%4]) m0[i][7:1] <= d[7:1]; end
  always @(posedge clk) begin for (i = 0; i < 2; i = i + 1) if (we[i%4]) m0[i][11:8] <= (d[11:8]^e[11:8]); if (we[1]) m0[(a+1'd1)][11:8] <= (d[11:8]^e[11:8]); end
  always @(posedge clk) begin if (we[2]) m0[a^b][5:0] <= ~e[5:0]; end
  always @(posedge clk) begin for (i = 0; i < 2; i = i + 1) if (we[i%4]) m0[i][11:6] <= e[11:6]; end
  always @(negedge clk) begin if (we[0]) m1[a][2:0] <= d[2:0]; end
  always @(posedge clk) begin if (we[0]) m1[(a+1'd1)][7:3] <= ~e[7:3]; end
  always @(posedge clk) begin case (we[1:0]) 0: m1[a][10:8] <= m1[b][10:8]; 1, 2: m1[a][10:8] <= d[10:8]; default: ; endcase end
  always @(posedge clk) begin for (i = 0; i < 2; i = i + 1) if (we[i%4]) m1[i][11:11] <= ~e[11:11]; for (i = 0; i < 2; i = i + 1) if (we[i%4]) m1[i][11:11] <= m1[b][11:11]; if (we[1]) m1[a][11:11] <= (d[11:11]^e[11:11]); end
  always @(negedge clk) begin case (we[1:0]) 0: m1[0][10:8] <= (d[10:8]^e[10:8]); 1, 2: m1[0][10:8] <= e[10:8]; default: ; endcase if (we[1]) m1[a^b][10:8] <= e[10:8]; end
  assign q = m1[1]; assign p = m1[1] ^ m0[1];
  always @(posedge clk) t <= m1[(a+1'd1)];
  assign x = (m0[0] << 0) ^ (m0[1] << 1) ^ (m1[0] << 0) ^ (m1[1] << 1);
endmodule

module case_999530543(input clk, input clk2, input rst_n, input en, input [15:0] d, input [7:0] e, output [11:0] o_w0_q, output [11:0] o_w0_p, output [11:0] o_w0_t, output [11:0] o_w0_x, output [11:0] o_w1_q, output [11:0] o_w1_p, output [11:0] o_w1_t, output [11:0] o_w1_x);
  reg half = 0; always @(posedge clk) half <= ~half;
  wire [23:0] bus0 = {d, e};
  wire [11:0] w0_q;
  wire [11:0] w0_p;
  wire [11:0] w0_t;
  wire [11:0] w0_x;
  case_999530543_u0 u0(.clk(clk2), .rst(~bus0[23]), .we(bus0[4:1] ^ {d, e}), .a(bus0[16:16] ^ {d, e}), .b(bus0[3:3]), .d(bus0[22:11]), .e(bus0[20:9]), .q(w0_q), .p(w0_p), .t(w0_t), .x(w0_x));
  wire [71:0] bus1 = {w0_q, w0_p, w0_t, w0_x, bus0};
  wire [11:0] w1_q;
  wire [11:0] w1_p;
  wire [11:0] w1_t;
  wire [11:0] w1_x;
  case_999530543_u0 u1(.clk(clk), .rst(~rst_n), .we(bus1[67:64] ^ {d, e}), .a(bus1[65:65]), .b(bus1[41:41]), .d(bus1[39:28]), .e(bus1[61:50]), .q(w1_q), .p(w1_p), .t(w1_t), .x(w1_x));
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
