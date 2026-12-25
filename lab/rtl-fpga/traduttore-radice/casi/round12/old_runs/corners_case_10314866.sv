
module case_10314866(input clk, input clk2, input clk3, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [53:0] o, output [1:0] p);
  reg [5:0] q1 = 0; always @(posedge clk2) q1 <= $past((d - 6'd63), 2);
  localparam [5:0] t2 [0:7] = '{6'd0, 6'h2a, 6'd63, 6'd5, 6'd0, 6'd0, 6'h2a, 6'h2a};
  reg [5:0] q3; always @(posedge clk) q3 <= t2[(((q1 + 6'd5)) / 6) & 7];
  reg [5:0] q4 = 6'd0;
  always @(posedge clk) q4 <= e;
  reg [5:0] \q5# ; always @(posedge clk) \q5#  <= (d ^ 6'h2a);
  wire r6 = rst_n & sel;
  reg [5:0] q7 = 0; always @(posedge clk or negedge rst_n) if (!rst_n) q7 <= 6'd0; else if ($fell(sel) | $stable((e - 6'd0))) q7 <= (e - 6'd0);
  localparam q8_on = 0; reg [5:0] q8 = 6'h2a;
  always @(posedge clk3 or negedge r6) if (!rst_n) q8 <= 0; else if (q8_on) q8 <= e;
  reg [5:0] ram9 [0:7]; wire [2:0] ram9_a = (q8 & q7); wire [2:0] ram9_b = e; wire [5:0] ram9_d = (en ? \q5#  : \q5# ); wire [5:0] ram9_e = (q4[3] ? e : d); reg [5:0] rd10;
  integer ram9_ia; always @(posedge clk3) begin if (sel) for (ram9_ia = 0; ram9_ia < 3; ram9_ia = ram9_ia + 1) if (d[ram9_ia]) ram9[ram9_a][ram9_ia * 2 +: 2] <= ram9_d[ram9_ia * 2 +: 2]; rd10 <= ram9[ram9_a]; end
  integer ram9_ib; always @(posedge clk2) begin if (sel) for (ram9_ib = 0; ram9_ib < 3; ram9_ib = ram9_ib + 1) if (q7[ram9_ib]) ram9[ram9_b][ram9_ib * 2 +: 2] <= ram9_e[ram9_ib * 2 +: 2]; end
  wire [5:0] t11 [0:7]; assign t11[0] = e; assign t11[1] = \q5# ; assign t11[2] = q7; assign t11[3] = e; assign t11[4] = q3; assign t11[5] = q8; assign t11[6] = rd10; assign t11[7] = \q5# ;
  wire [5:0] q12 = t11[((((q1 - e)) / 5) % 7) & 7];
  reg [5:0] q13;
  always @(posedge clk or negedge r6) if (!r6) q13 <= 6'd63; else q13 <= (q7 & 6'h2a);
  assign o = {q1, q3, q4, \q5# , q7, q8, rd10, q12, q13}; assign p = {en, sel};
endmodule
