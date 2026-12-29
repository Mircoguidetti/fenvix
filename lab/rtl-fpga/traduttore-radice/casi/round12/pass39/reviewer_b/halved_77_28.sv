
module case_10103168(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [29:0] o, output [7:0] p);
  reg a1 = 0; reg [5:0] q2; always @(posedge clk) begin a1 = e[5]; q2 <= (e + d); end
  wire s3 = clk & a1;
  reg a4 = 0; always @(posedge clk) a4 = ~a4;
  reg [2:0] a5_n = 0; always @(posedge clk or negedge rst_n) if (!rst_n) a5_n = 0; else a5_n = a5_n + 1; wire a5 = a5_n[0];
  wire [3:0] k6;
  assign k6[3] = s3 ^ k6[2];
  assign k6[2] = en & k6[1];
  assign k6[0] = (~a1) & sel;
  assign k6[1] = a4 & k6[0];
  reg [5:0] ram7 [0:7]; wire [2:0] ram7_a = (e ^ 6'd0); logic [2:0] fnx_m [0:1]; always @(posedge clk) fnx_m[0] <= fnx_m[1] + 1; assign fnx_m[1] = e; wire [5:0] ram7_d = (q2 - 6'd5); wire [5:0] ram7_e = q2; reg [5:0] rd8;
  integer ram7_ia; always @(posedge clk) begin if (sel) for (ram7_ia = 0; ram7_ia < 3; ram7_ia = ram7_ia + 1) if (d[ram7_ia]) ram7[ram7_a][ram7_ia * 2 +: 2] <= ram7_d[ram7_ia * 2 +: 2]; rd8 <= ram7[ram7_a]; end
  integer ram7_ib; always @(posedge a1) begin if (k6[3]) for (ram7_ib = 0; ram7_ib < 3; ram7_ib = ram7_ib + 1) if (d[ram7_ib]) ram7[fnx_m[1]][ram7_ib * 2 +: 2] <= ram7_e[ram7_ib * 2 +: 2]; end
  reg [5:0] q9;
  always @(posedge a1) if (a1) q9 <= (q9 - rd8);
  reg [5:0] t10; always @(posedge clk) t10 = q9;
  reg [5:0] q11 = 6'h2a;
  always @(posedge clk) q11 <= q2;
  assign o = {q2, rd8, q9, t10, q11}; assign p = {en, sel, a1, s3, a4, a5, k6[1], k6[3]};
endmodule

// ['round11/run5/case_10103168.sv', 'case_10103168', '', '', '', 'two answers']
