
module case_10005697(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [23:0] o, output [5:0] p);
  reg div1; always @(posedge clk2 or negedge rst_n) if (!rst_n) div1 <= 0; else div1 <= ~div1;
  reg [5:0] ram2 [0:3]; wire [2:0] ram2_a = (e[1] ? e : e); wire [2:0] ram2_b = (e & 6'h2a); wire [5:0] ram2_d = (e | 6'd5); wire [5:0] ram2_e = (d | 6'd5); reg [5:0] rd3;
  integer ram2_ia; always @(posedge clk2) begin if (div1) for (ram2_ia = 0; ram2_ia < 3; ram2_ia = ram2_ia + 1) if (d[ram2_ia]) ram2[ram2_a][ram2_ia * 2 +: 2] <= ram2_d[ram2_ia * 2 +: 2]; rd3 <= ram2[ram2_a]; end
  integer ram2_ib; always @(posedge clk) begin if (sel) for (ram2_ib = 0; ram2_ib < 3; ram2_ib = ram2_ib + 1) if (d[ram2_ib]) ram2[ram2_b][ram2_ib * 2 +: 2] <= ram2_e[ram2_ib * 2 +: 2]; end
  reg a4 = 0; always @(posedge clk) a4 = ~a4;
  reg [5:0] ram5 [0:7]; wire [2:0] ram5_a = (d ^ d); wire [2:0] ram5_b = e; wire [5:0] ram5_d = e; wire [5:0] ram5_e = (e - 6'd0); reg [5:0] rd6;
  integer ram5_ia; always @(posedge clk) begin if (div1) for (ram5_ia = 0; ram5_ia < 3; ram5_ia = ram5_ia + 1) if (e[ram5_ia]) ram5[ram5_a][ram5_ia * 2 +: 2] <= ram5_d[ram5_ia * 2 +: 2]; rd6 <= ram5[ram5_a]; end
  integer ram5_ib; always @(posedge a4) begin if (div1) for (ram5_ib = 0; ram5_ib < 3; ram5_ib = ram5_ib + 1) if (d[ram5_ib]) ram5[ram5_b][ram5_ib * 2 +: 2] <= ram5_e[ram5_ib * 2 +: 2]; end
  reg [5:0] q7;
  always @(posedge clk) q7 <= (e[1] ? rd3 : e);
  wire b8 = (((~a4) | d[1]) | rd6[3]);
  wire s9 = clk | sel;
  reg [5:0] q10;
  always @(negedge div1 or negedge rst_n) if (!rst_n) q10 <= 6'd5; else if (!rst_n) q10 <= 6'h2a; else q10 <= (div1 ? q10 : rd6);
  assign o = {rd3, rd6, q7, q10}; assign p = {en, sel, div1, a4, b8, s9};
endmodule
