interface Mu5(input c, input [5:0] x);
  reg [5:0] q; reg [1:0] n = 0; always @(posedge c) begin n = n + 1; if (n[0]) q <= x ^ 6'd5; end
endinterface
module case_10107878(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [29:0] o, output [6:0] p, output logic [5:0] o_v6 [0:3]);
  reg [5:0] l1; always @* if (sel) l1 = e;
  reg a2 = 0; reg [5:0] q3; always @(posedge clk) begin a2 = en; q3 <= ((~sel) ? l1 : d); end
  reg a4 = 0; always @(posedge clk) a4 = ~a4;
  Mu5 u5(.c(clk), .x(l1)); wire [5:0] u5_y = u5.q; wire u5_k = u5.n[1];
  reg [5:0] v6 [0:3], v6_d [0:3]; always_comb begin v6_d = v6; if ((~en)) v6_d[d[1:0]] = v6_d[d[1:0]] + 1; if ((~a2)) v6_d[e[1:0]] = (e | q3); end
  always_ff @(posedge u5_k or negedge rst_n) if (!rst_n) v6 <= '{default: 0}; else v6 <= v6_d; assign o_v6 = v6;
  wire [3:0] k7;
  assign k7[3] = a2 | k7[2];
  assign k7[0] = (~sel) ^ (~u5_k);
  assign k7[2] = (u5_k ^ a4) | k7[1];
  assign k7[1] = u5_y[1] ^ k7[0];
  reg [5:0] q8;
  always @(negedge clk) if (!rst_n) q8 <= 6'd5; else if (a2) q8 <= ((~a2) ? q8 : e); else q8 <= (q8 + 6'd5);
  assign o = {l1, q3, u5_y, v6[0], q8}; assign p = {en, sel, a2, a4, u5_k, k7[1], k7[3]};
endmodule
