
module case_10105733(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [23:0] o, output [3:0] p);
  reg [5:0] q1;
  always @(posedge clk2 or negedge rst_n) if (!rst_n) q1 <= 6'd63; else if (d[3]) q1 <= (e + 6'h2a);
  reg [5:0] ram2 [0:3]; wire [2:0] ram2_a = (e | 6'd0); wire [2:0] ram2_b = d; wire [5:0] ram2_d = (q1 & 6'd0); wire [5:0] ram2_e = q1; reg [5:0] rd3;
  integer ram2_ia; always @(posedge clk2) begin if (en) for (ram2_ia = 0; ram2_ia < 3; ram2_ia = ram2_ia + 1) if (e[ram2_ia]) ram2[ram2_a][ram2_ia * 2 +: 2] <= ram2_d[ram2_ia * 2 +: 2]; rd3 <= ram2[ram2_a]; end
  integer ram2_ib; always @(posedge clk) begin if (((d[5] ^ en) ^ en)) for (ram2_ib = 0; ram2_ib < 3; ram2_ib = ram2_ib + 1) if (q1[ram2_ib]) ram2[ram2_b][ram2_ib * 2 +: 2] <= ram2_e[ram2_ib * 2 +: 2]; end
  reg [5:0] t4; always @(posedge clk) t4 = rd3;
  wire s5 = clk2 ^ en;
  reg div6; always @(posedge clk2 or negedge rst_n) if (!rst_n) div6 <= 0; else div6 <= ~div6;
  reg [5:0] q7;
  always @(posedge clk) if (e[0]) q7 <= (q7 - e);
  assign o = {q1, rd3, t4, q7}; assign p = {en, sel, s5, div6};
endmodule
