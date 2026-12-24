
module case_10107053(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [35:0] o, output [2:0] p, output logic [5:0] o_v1 [0:3], output logic [5:0] o_v4 [0:3]);
  reg [5:0] v1 [0:3], v1_d [0:3]; always_comb begin v1_d = v1; if ((e[5] | (en ^ d[4]))) v1_d[e[1:0]] = v1_d[e[1:0]] + 1; if (en) v1_d[e[1:0]] = d; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) v1 <= '{default: 0}; else v1 <= v1_d; assign o_v1 = v1;
  reg [5:0] ram2 [0:3]; wire [2:0] ram2_a = e; wire [2:0] ram2_b = e; wire [5:0] ram2_d = (e & d); wire [5:0] ram2_e = (v1[2][4] ? v1[2] : d); reg [5:0] rd3;
  integer ram2_ia; always @(posedge clk) begin if (en) for (ram2_ia = 0; ram2_ia < 3; ram2_ia = ram2_ia + 1) if (e[ram2_ia]) ram2[ram2_a][ram2_ia * 2 +: 2] <= ram2_d[ram2_ia * 2 +: 2]; rd3 <= ram2[ram2_a]; end
  integer ram2_ib; always @(posedge clk2) begin if (sel) for (ram2_ib = 0; ram2_ib < 3; ram2_ib = ram2_ib + 1) if (e[ram2_ib]) ram2[ram2_b][ram2_ib * 2 +: 2] <= ram2_e[ram2_ib * 2 +: 2]; end
  reg [5:0] v4 [0:3], v4_d [0:3]; always_comb begin v4_d = v4; if (rd3[0]) v4_d[d[1:0]] = v4_d[d[1:0]] + 1; if (en) v4_d[e[1:0]] = v1[2]; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) v4 <= '{default: 0}; else v4 <= v4_d; assign o_v4 = v4;
  wire b5 = en;
  reg [5:0] q6;
  always @(negedge clk) q6 <= (q6 - 6'h2a);
  reg [5:0] q7;
  always_ff @(posedge clk2 iff (((~sel) ^ en) & sel)) q7 <= v4[2];
  reg [5:0] q8;
  always @(posedge clk or negedge rst_n) if (!rst_n) q8 <= rd3; else q8 <= (q6[2] ? q8 : rd3);
  assign o = {v1[2], rd3, v4[2], q6, q7, q8}; assign p = {en, sel, b5};
endmodule
