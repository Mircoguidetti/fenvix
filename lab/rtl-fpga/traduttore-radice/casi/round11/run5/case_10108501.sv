
module case_10108501(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [35:0] o, output [2:0] p, output logic [5:0] o_v2 [0:3]);
  reg [1:0] r1_s; always @(posedge clk or negedge rst_n) if (!rst_n) r1_s <= 0; else r1_s <= {r1_s[0], 1'b1}; wire r1 = r1_s[1];
  reg [5:0] v2 [0:3], v2_d [0:3]; always_comb begin v2_d = v2; if (e[1]) v2_d[d[1:0]] = v2_d[d[1:0]] + 1; if (e[4]) v2_d[e[1:0]] = (en ? d : d); end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) v2 <= '{default: 0}; else v2 <= v2_d; assign o_v2 = v2;
  reg [5:0] q3 = 6'd5;
  always @(posedge clk or negedge rst_n) if (!rst_n) q3 <= 6'd0; else if (sel) q3 <= (q3 ^ 6'd0);
  reg [5:0] q4;
  always @(posedge clk or negedge rst_n) if (!rst_n) q4 <= 6'd5; else if (e[2]) q4 <= (q3 | d);
  reg a5 = 0; always @(posedge clk) a5 = ~a5;
  reg [5:0] ram6 [0:7]; wire [2:0] ram6_a = d; wire [2:0] ram6_b = (e | 6'd63); wire [5:0] ram6_d = (sel ? d : v2[1]); wire [5:0] ram6_e = (v2[1] | 6'd0); reg [5:0] rd7;
  integer ram6_ia; always @(posedge clk) begin if (sel) for (ram6_ia = 0; ram6_ia < 3; ram6_ia = ram6_ia + 1) if (q3[ram6_ia]) ram6[ram6_a][ram6_ia * 2 +: 2] <= ram6_d[ram6_ia * 2 +: 2]; rd7 <= ram6[ram6_a]; end
  integer ram6_ib; always @(posedge a5) begin if (en) for (ram6_ib = 0; ram6_ib < 3; ram6_ib = ram6_ib + 1) if (v2[1][ram6_ib]) ram6[ram6_b][ram6_ib * 2 +: 2] <= ram6_e[ram6_ib * 2 +: 2]; end
  reg [5:0] ram8 [0:7]; wire [2:0] ram8_a = (e & rd7); wire [2:0] ram8_b = (sel ? q3 : q4); wire [5:0] ram8_d = (q4 | q3); wire [5:0] ram8_e = (q3 + 6'd0); reg [5:0] rd9;
  integer ram8_ia; always @(posedge a5) begin if (a5) for (ram8_ia = 0; ram8_ia < 3; ram8_ia = ram8_ia + 1) if (q4[ram8_ia]) ram8[ram8_a][ram8_ia * 2 +: 2] <= ram8_d[ram8_ia * 2 +: 2]; rd9 <= ram8[ram8_a]; end
  integer ram8_ib; always @(posedge clk) begin if (en) for (ram8_ib = 0; ram8_ib < 3; ram8_ib = ram8_ib + 1) if (d[ram8_ib]) ram8[ram8_b][ram8_ib * 2 +: 2] <= ram8_e[ram8_ib * 2 +: 2]; end
  reg [5:0] q10 = 6'd5;
  always @(negedge clk) q10 <= q3;
  assign o = {v2[1], q3, q4, rd7, rd9, q10}; assign p = {en, sel, a5};
endmodule
