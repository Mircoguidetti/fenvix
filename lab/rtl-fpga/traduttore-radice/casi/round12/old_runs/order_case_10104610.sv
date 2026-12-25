
module case_10104610(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [35:0] o, output [3:0] p);
  reg f1; always @(negedge clk or negedge rst_n) if (!rst_n) f1 <= 1; else f1 <= (d[3] ^ (~en));
  reg [5:0] ram2 [0:3]; wire [2:0] ram2_a = d; wire [2:0] ram2_b = (e & 6'd5); wire [5:0] ram2_d = e; wire [5:0] ram2_e = d; reg [5:0] rd3;
  integer ram2_ia; always @(posedge clk2) begin if (e[1]) for (ram2_ia = 0; ram2_ia < 3; ram2_ia = ram2_ia + 1) if (e[ram2_ia]) ram2[ram2_a][ram2_ia * 2 +: 2] <= ram2_d[ram2_ia * 2 +: 2]; rd3 <= ram2[ram2_a]; end
  integer ram2_ib; always @(posedge clk) begin if ((((d[1] & sel) ^ d[3]) | e[2])) for (ram2_ib = 0; ram2_ib < 3; ram2_ib = ram2_ib + 1) if (e[ram2_ib]) ram2[ram2_b][ram2_ib * 2 +: 2] <= ram2_e[ram2_ib * 2 +: 2]; end
  reg [5:0] t4; always @(posedge clk) t4 = t4;
  reg [5:0] q5 = 6'd0;
  always @(posedge clk) if (!f1) q5 <= 6'd0; else q5 <= ((d[5] | f1) ? d : e);
  reg [5:0] q6 = 6'h2a;
  always @(negedge clk) if (!f1) q6 <= 6'd0; else if (en) q6 <= q6;
  reg a7 = 0; reg [5:0] q8; always @(posedge clk) begin a7 = e[2]; q8 <= (t4 & 6'd63); end
  reg [5:0] q9;
  always @(posedge a7 or negedge rst_n) if (!rst_n) q9 <= 6'd0; else if (!rst_n) q9 <= 6'd63; else q9 <= q9;
  assign o = {rd3, t4, q5, q6, q8, q9}; assign p = {en, sel, f1, a7};
endmodule
