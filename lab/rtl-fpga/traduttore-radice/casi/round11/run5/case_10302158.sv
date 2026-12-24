
module case_10302158(input clk, input clk2, input clk3, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [29:0] o, output [4:0] p);
  reg a1 = 0; reg [5:0] q2; always @(posedge clk) begin a1 = sel; q2 <= (en ? d : e); end
  reg [5:0] q3 = 6'd0;
  always @(posedge clk or negedge rst_n) if (!rst_n) q3 <= 6'd63; else if (!rst_n) q3 <= 6'd63; else q3 <= e;
  reg a4 = 0; always @(posedge clk) a4 = ~a4;
  reg a5 = 0; always @(posedge a4) a5 = ~a5;
  reg [5:0] ram6 [0:3]; wire [2:0] ram6_a = (q3 ^ 6'd5); wire [2:0] ram6_b = (q2 & e); wire [5:0] ram6_d = q2; wire [5:0] ram6_e = (d ^ q3); reg [5:0] rd7;
  integer ram6_ia; always @(posedge a5) begin if (((~a4) | e[5])) for (ram6_ia = 0; ram6_ia < 3; ram6_ia = ram6_ia + 1) if (q3[ram6_ia]) ram6[ram6_a][ram6_ia * 2 +: 2] <= ram6_d[ram6_ia * 2 +: 2]; rd7 <= ram6[ram6_a]; end
  integer ram6_ib; always @(posedge clk) begin if (q2[4]) for (ram6_ib = 0; ram6_ib < 3; ram6_ib = ram6_ib + 1) if (e[ram6_ib]) ram6[ram6_b][ram6_ib * 2 +: 2] <= ram6_e[ram6_ib * 2 +: 2]; end
  reg hold9; always @* if (!a4) hold9 = (~a1); wire gclk8 = a4 & hold9;
  localparam q10_on = 0; reg [5:0] q10 = 6'd5;
  always @(posedge clk or negedge a1) if (!rst_n) q10 <= 0; else if (q10_on) q10 <= d;
  reg [5:0] q11;
  always @(posedge clk) q11 <= (rd7 | q3);
  assign o = {q2, q3, rd7, q10, q11}; assign p = {en, sel, a1, a4, a5};
endmodule
