
module case_10313015(input clk, input clk2, input clk3, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [47:0] o, output [1:0] p);
  reg [5:0] q1;
  always @(negedge clk) q1 <= (q1 + 6'd63);
  reg [5:0] q2 = 6'd63;
  always_ff @(negedge clk iff (sel | (~en))) if (e[1]) q2 <= q2; else q2 <= (e + d);
  reg [5:0] ram3 [0:3]; wire [2:0] ram3_a = d; wire [2:0] ram3_b = (e & 6'd5); wire [5:0] ram3_d = (q2 - e); wire [5:0] ram3_e = q2; reg [5:0] rd4;
  integer ram3_ia; always @(posedge clk) begin if (en) for (ram3_ia = 0; ram3_ia < 3; ram3_ia = ram3_ia + 1) if (e[ram3_ia]) ram3[ram3_a][ram3_ia * 2 +: 2] <= ram3_d[ram3_ia * 2 +: 2]; rd4 <= ram3[ram3_a]; end
  integer ram3_ib; always @(posedge clk2) begin if (sel) for (ram3_ib = 0; ram3_ib < 3; ram3_ib = ram3_ib + 1) if (d[ram3_ib]) ram3[ram3_b][ram3_ib * 2 +: 2] <= ram3_e[ram3_ib * 2 +: 2]; end
  reg [5:0] q5 = 0; always @(posedge clk2) if (!rst_n) q5 <= 6'h2a; else q5 <= $past(d, 2);
  always @(posedge clk2) if (((sel & (q5[1] | sel)) ^ en)) $display("%d", q2);
  reg [5:0] q6;
  always_ff @(posedge clk2 iff sel) q6 <= ((~sel) ? d : q5);
  reg [5:0] q7;
  always @(negedge clk2) if (sel) q7 <= (q5 - 6'h2a); else q7 <= (e & q1);
  reg [5:0] q8 = 6'h2a;
  always @(posedge clk2 or negedge rst_n) if (!rst_n) q8 <= 6'd5; else q8 <= (q8 + q1);
  reg [5:0] q9;
  always_ff @(posedge clk iff (~sel)) q9 <= (e[2] ? q8 : q2);
  assign o = {q1, q2, rd4, q5, q6, q7, q8, q9}; assign p = {en, sel};
endmodule
