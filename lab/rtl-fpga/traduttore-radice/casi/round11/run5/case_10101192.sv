interface Mu1(input c, input [5:0] x);
  reg [5:0] q; reg [1:0] n = 0; always @(posedge c) begin n = n + 1; if (n[0]) q <= x ^ 6'd63; end
endinterface
module case_10101192(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [17:0] o, output [7:0] p);
  Mu1 u1(.c(clk), .x(e)); wire [5:0] u1_y = u1.q; wire u1_k = u1.n[1];
  reg [2:0] a2_n = 0; always @(posedge u1_k or negedge rst_n) if (!rst_n) a2_n = 0; else a2_n = a2_n + 1; wire a2 = a2_n[0];
  wire [3:0] k3;
  assign k3[2] = (~sel) & k3[1];
  assign k3[3] = (~a2) & k3[2];
  assign k3[0] = (~a2) | a2;
  assign k3[1] = d[1] & k3[0];
  wire [3:0] k4;
  assign k4[0] = k3[3] & en;
  assign k4[1] = a2 ^ k4[0];
  assign k4[2] = d[1] ^ k4[1];
  assign k4[3] = a2 & k4[2];
  reg [5:0] z5; always @(posedge u1_k) if (u1_k) z5 <= (e - 6'd0); else z5 = (d - 6'd5);
  reg [5:0] q6 = 6'h2a;
  always @(posedge clk) if ((a2 | (d[5] & k3[3]))) q6 <= (d | 6'h2a);
  assign o = {u1_y, z5, q6}; assign p = {en, sel, u1_k, a2, k3[1], k3[3], k4[1], k4[3]};
endmodule
