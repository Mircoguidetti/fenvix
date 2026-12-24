
module case_10103753(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [29:0] o, output [3:0] p);
  reg div1 = 0; always @(posedge clk or negedge rst_n) if (!rst_n) div1 <= 0; else div1 <= ~div1;
  reg a2 = 0; always @(posedge clk) a2 = ~a2;
  reg [5:0] l3; always @* if (!rst_n) l3 = 6'h2a; else if (clk) l3 = d;
  reg [5:0] ram4 [0:3]; wire [2:0] ram4_a = (e ^ 6'd63); wire [2:0] ram4_b = (e[3] ? e : l3); wire [5:0] ram4_d = (e - e); wire [5:0] ram4_e = (l3 ^ 6'd5); reg [5:0] rd5;
  integer ram4_ia; always @(posedge clk) begin if (d[4]) for (ram4_ia = 0; ram4_ia < 3; ram4_ia = ram4_ia + 1) if (l3[ram4_ia]) ram4[ram4_a][ram4_ia * 2 +: 2] <= ram4_d[ram4_ia * 2 +: 2]; rd5 <= ram4[ram4_a]; end
  integer ram4_ib; always @(posedge a2) begin if (en) for (ram4_ib = 0; ram4_ib < 3; ram4_ib = ram4_ib + 1) if (l3[ram4_ib]) ram4[ram4_b][ram4_ib * 2 +: 2] <= ram4_e[ram4_ib * 2 +: 2]; end
  reg [5:0] t6; always @(posedge div1 or negedge rst_n) if (!rst_n) t6 = 6'd63; else t6 = t6;
  reg [5:0] q7;
  always @(posedge a2 or negedge rst_n) if (!rst_n) q7 <= 6'd5; else if (en) q7 <= (div1 ? rd5 : e);
  reg [5:0] q8;
  always @(posedge clk or negedge rst_n) if (!rst_n) q8 <= 6'd5; else if (!rst_n) q8 <= 6'd0; else q8 <= (en ? q8 : q7);
  assign o = {l3, rd5, t6, q7, q8}; assign p = {en, sel, div1, a2};
endmodule
