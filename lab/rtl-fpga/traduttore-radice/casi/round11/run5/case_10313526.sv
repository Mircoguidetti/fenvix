
module case_10313526(input clk, input clk2, input clk3, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [29:0] o, output [4:0] p);
  reg [5:0] ram1 [0:7]; wire [2:0] ram1_a = (en ? e : e); wire [2:0] ram1_b = (((en | en) & sel) ? d : d); wire [5:0] ram1_d = d; wire [5:0] ram1_e = e; reg [5:0] rd2;
  integer ram1_ia; always @(posedge clk2) begin if ((sel | (d[0] & (d[1] | d[4])))) for (ram1_ia = 0; ram1_ia < 3; ram1_ia = ram1_ia + 1) if (e[ram1_ia]) ram1[ram1_a][ram1_ia * 2 +: 2] <= ram1_d[ram1_ia * 2 +: 2]; rd2 <= ram1[ram1_a]; end
  integer ram1_ib; always @(posedge clk) begin if (d[0]) for (ram1_ib = 0; ram1_ib < 3; ram1_ib = ram1_ib + 1) if (e[ram1_ib]) ram1[ram1_b][ram1_ib * 2 +: 2] <= ram1_e[ram1_ib * 2 +: 2]; end
  wire [5:0] t3 [0:7]; assign t3[0] = rd2; assign t3[1] = d; assign t3[2] = e; assign t3[3] = d; assign t3[4] = e; assign t3[5] = d; assign t3[6] = d; assign t3[7] = e;
  wire [5:0] q4 = t3[((e) / 11) & 7];
  wire h5, h6;
  assign h5 = q4[5] & h6;
  assign h6 = q4[0] | h5;
  localparam q7_on = 1; reg [5:0] q7 = 6'd63;
  reg [5:0] q7_m [0:3]; always @(posedge clk) if (q7_on && rd2[5]) q7_m[rd2[1:0]] <= (d & q4); always @* q7 = q7_m[d[1:0]];
  wire [5:0] t8 [0:7]; assign t8[0] = d; assign t8[1] = q4; assign t8[2] = e; assign t8[3] = d; assign t8[4] = d; assign t8[5] = d; assign t8[6] = d; assign t8[7] = q7;
  reg [5:0] q9; always @(posedge clk) q9 <= t8[((((rd2 & q7)) / 7) % 7) & 7];
  reg [2:0] a10_n = 0; always @(posedge clk2 or negedge rst_n) if (!rst_n) a10_n = 0; else a10_n = a10_n + 1; wire a10 = a10_n[1];
  reg [5:0] q11;
  always_ff @(posedge clk iff (sel ^ q7[2])) q11 <= (rd2 | rd2);
  assign o = {rd2, q4, q7, q9, q11}; assign p = {en, sel, h5, h6, a10};
endmodule
