interface Mu1(input c, input [5:0] x);
  reg [5:0] q; reg [1:0] n = 0; always @(posedge c) begin n <= n + 1; if (n[0]) q <= x ^ 6'd63; end
endinterface
module case_10203507_u0(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [17:0] o, output [7:0] p);
  Mu1 u1(.c(clk), .x(d)); wire [5:0] u1_y = u1.q; wire u1_k = u1.n[1];
  wire h2, h3;
  assign h2 = e[4] & h3;
  assign h3 = d[1] | h2;
  reg [2:0] a4_n = 0; always @(posedge u1_k or negedge rst_n) if (!rst_n) a4_n = 0; else a4_n = a4_n + 1; wire a4 = a4_n[0];
  reg [5:0] q5;
  always @(posedge clk) if (!rst_n) q5 <= 6'd5; else if (sel) q5 <= (d & u1_y);
  reg hold7; always @(negedge u1_k) hold7 <= d[5]; wire gclk6 = u1_k & hold7;
  wire [3:0] k8;
  assign k8[0] = q5[2] ^ u1_k;
  assign k8[2] = ((~en) & h3) & k8[1];
  assign k8[3] = (~h2) ^ k8[2];
  assign k8[1] = e[0] & k8[0];
  reg [5:0] q9;
  always @(posedge clk or negedge rst_n) if (!rst_n) q9 <= 6'd5; else if (u1_k) q9 <= q9;
  assign o = {u1_y, q5, q9}; assign p = {en, sel, u1_k, h2, h3, a4, k8[1], k8[3]};
endmodule

module case_10203507_u1(input clk, input rst, input rst_n, input [0:0] a, input [3:0] b, input signed [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [31:0] g, output reg [32:0] q0, output reg signed [11:0] q1, output reg signed [0:0] q2, output reg [2:0] q3); // verilator no_inline_module

  reg signed [15:0] r0;
  always @(posedge clk) if (d[3]) r0 <= |(c[3:2]); else if (a) r0 <= r0 + 1;
  always @(posedge clk) q0 <= r0;
  always @(posedge clk) unique case (d[7:5]) 3'b000: q1 <= (d[7:5] - &(f[8:6])); 3'b010: q1 <= (d << 0); 3'd5: q1 <= (($signed(c) != d[7:2]) * (c | b[1:0])); default: ; endcase
  function automatic [11:0] f2(input [4:0] x, input signed [3:0] y); reg [2:0] t; begin t = y; case (y[1:0]) 0: t = y; default: ; endcase if (x == y) f2 = t; else f2 = t >>> 1; end endfunction
  always @(posedge clk) q2 <= f2(((c < g) == f), (a + ($signed(d) - d[5:3]))) + f2(c, e);
  reg [16:0] x3, y3; always @(posedge clk) begin x3 = c[3:3]; if (b) x3[8:0] = ((f[10:6] < x3) >> 0); y3 = x3 ^ f[10:5]; q3 <= y3 - x3; end
endmodule

module case_10203507(input clk, input clk2, input rst_n, input en, input [15:0] d, input [7:0] e, output [98:0] o);
  reg open2 = 0; always @(negedge clk) open2 <= en; wire gate2 = clk & open2;
  reg [1:0] late; always @(posedge clk or negedge rst_n) if (!rst_n) late <= 0; else late <= {late[0], 1'b1};
  wire [23:0] bus0 = {d, e};
  wire [17:0] w0_o;
  wire [7:0] w0_p;
  case_10203507_u0 u0(.clk(clk), .clk2(gate2), .rst_n(rst_n), .en(bus0[21:21]), .sel(bus0[5:5]), .d(bus0[20:15]), .e(bus0[22:17]), .o(w0_o), .p(w0_p));
  wire [49:0] bus1 = {w0_o, w0_p, bus0};
  wire [32:0] w1_q0;
  wire [11:0] w1_q1;
  wire [0:0] w1_q2;
  wire [2:0] w1_q3;
  case_10203507_u1 u1(.clk(clk), .rst(~bus1[13]), .rst_n(rst_n), .a(bus1[48:48] ^ {d, e}), .b(bus1[28:25]), .c(bus1[12:9]), .d(bus1[40:33]), .e(bus1[47:40]), .f(bus1[19:7]), .g(bus1[32:1]), .q0(w1_q0), .q1(w1_q1), .q2(w1_q2), .q3(w1_q3));
  wire some1 = w1_q0[0];
  assign o = {w1_q0, w1_q1, w1_q2, w1_q3, bus1};
endmodule
