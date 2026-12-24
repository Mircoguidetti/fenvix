
module case_10300191(input clk, input clk2, input clk3, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [53:0] o, output [3:0] p);
  localparam q1_on = 0; reg [5:0] q1 = 6'd0;
  always @(posedge clk2 or negedge rst_n) if (!rst_n) q1 <= 0; else if (q1_on) q1 <= e;
  reg a2 = 0; reg [5:0] q3; always @(posedge clk) begin a2 = en; q3 <= (((~en) ^ d[3]) ? e : d); end
  reg [5:0] q4 = 0; always @(posedge clk) if (!rst_n) q4 <= 6'd63; else if ($changed((d & 6'd5))) q4 <= (e & 6'd63);
  reg [5:0] q5;
  always @(negedge clk2 or negedge rst_n) if (!rst_n) q5 <= 6'd63; else if (!rst_n) q5 <= 6'd0; else q5 <= (q3 & d);
  localparam [5:0] t6 [0:7] = '{6'd63, 6'h2a, 6'd63, 6'h2a, 6'd63, 6'd63, 6'h2a, 6'd5};
  reg [5:0] q7; always @(posedge clk) q7 <= t6[(((q1 & 6'd5)) / 10) & 7];
  reg [5:0] t8; always @(posedge clk2) t8 = (q5 | 6'd5);
  reg a9 = 0; always @(posedge clk2) a9 = ~a9;
  reg [5:0] q10 = 0; always @(posedge a9) if ($rose(en)) q10 <= q10 + 1;
  reg [5:0] ram11 [0:3]; wire [2:0] ram11_a = (q7[2] ? d : e); wire [2:0] ram11_b = q4; wire [5:0] ram11_d = (q5 ^ e); wire [5:0] ram11_e = q5; reg [5:0] rd12;
  integer ram11_ia; always @(posedge clk2) begin if (en) for (ram11_ia = 0; ram11_ia < 3; ram11_ia = ram11_ia + 1) if (q10[ram11_ia]) ram11[ram11_a][ram11_ia * 2 +: 2] <= ram11_d[ram11_ia * 2 +: 2]; rd12 <= ram11[ram11_a]; end
  integer ram11_ib; always @(posedge a9) begin if ((q7[1] & q4[0])) for (ram11_ib = 0; ram11_ib < 3; ram11_ib = ram11_ib + 1) if (q5[ram11_ib]) ram11[ram11_b][ram11_ib * 2 +: 2] <= ram11_e[ram11_ib * 2 +: 2]; end
  reg [5:0] q13 = 6'd5;
  always @(posedge clk or negedge rst_n) if (!rst_n) q13 <= 6'd0; else q13 <= (q1 | q10);
  assign o = {q1, q3, q4, q5, q7, t8, q10, rd12, q13}; assign p = {en, sel, a2, a9};
endmodule
