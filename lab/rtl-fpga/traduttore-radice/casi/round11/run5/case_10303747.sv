interface Mu9(input c, input [5:0] x);
  reg [5:0] q; reg [1:0] n = 0; always @(posedge c) begin n = n + 1; if (n[0]) q <= x ^ 6'd0; end
endinterface
module case_10303747(input clk, input clk2, input clk3, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [41:0] o, output [4:0] p, output logic [5:0] o_v8 [0:3]);
  wire [5:0] w1 = (en ? e : d);
  reg [5:0] ram2 [0:7]; wire [2:0] ram2_a = (w1 | e); wire [2:0] ram2_b = d; wire [5:0] ram2_d = (en ? e : e); wire [5:0] ram2_e = (w1 - 6'd63); reg [5:0] rd3;
  integer ram2_ia; always @(posedge clk2) begin if (sel) for (ram2_ia = 0; ram2_ia < 3; ram2_ia = ram2_ia + 1) if (d[ram2_ia]) ram2[ram2_a][ram2_ia * 2 +: 2] <= ram2_d[ram2_ia * 2 +: 2]; rd3 <= ram2[ram2_a]; end
  integer ram2_ib; always @(posedge clk) begin if ((d[2] | sel)) for (ram2_ib = 0; ram2_ib < 3; ram2_ib = ram2_ib + 1) if (d[ram2_ib]) ram2[ram2_b][ram2_ib * 2 +: 2] <= ram2_e[ram2_ib * 2 +: 2]; end
  reg f4 = 0; always @(posedge clk2) f4 <= en;
  reg f5; always @(posedge clk or negedge rst_n) if (!rst_n) f5 <= 1; else f5 <= sel;
  reg [5:0] q6 = 0; always @(posedge clk or negedge rst_n) if (!rst_n) q6 <= 6'd0; else if ($rose((en ^ f4))) q6 <= q6 + 1;
  reg [5:0] t7; always @(posedge clk) t7 = (w1 & 6'd63);
  reg [5:0] v8 [0:3], v8_d [0:3]; always_comb begin v8_d = v8; if (w1[4]) v8_d[q6[1:0]] = v8_d[q6[1:0]] + 1; if (e[4]) v8_d[rd3[1:0]] = (e + 6'h2a); end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) v8 <= '{default: 0}; else v8 <= v8_d; assign o_v8 = v8;
  Mu9 u9(.c(clk2), .x(q6)); wire [5:0] u9_y = u9.q; wire u9_k = u9.n[1];
  reg [5:0] q10 = 6'd5;
  always @(posedge clk2 or negedge rst_n) if (!rst_n) q10 <= 6'd5; else if (q6[0]) q10 <= (v8[1] - u9_y);
  assign o = {w1, rd3, q6, t7, v8[1], u9_y, q10}; assign p = {en, sel, f4, f5, u9_k};
endmodule
