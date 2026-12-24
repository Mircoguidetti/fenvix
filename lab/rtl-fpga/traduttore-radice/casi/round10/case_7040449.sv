
module case_7040449(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [29:0] o, output [8:0] p);
  reg [5:0] q1 = 6'd5;
  always @(negedge clk2) if (!rst_n) q1 <= 6'd0; else if (((sel ^ e[2]) ^ e[1])) q1 <= (d[2] ? q1 : d);
  reg a2 = 0; reg [5:0] q3; always @(posedge clk) begin a2 = sel; q3 <= (e ^ 6'd5); end
  wire [3:0] k4;
  assign k4[0] = en & a2;
  assign k4[1] = a2 & k4[0];
  assign k4[3] = (q3[4] & q3[0]) ^ k4[2];
  assign k4[2] = en & k4[1];
  reg a5 = 0; always @(posedge clk) a5 = ~a5;
  integer i6; reg [5:0] q7, q8; always @(posedge clk) for (i6 = 0; i6 < 6; i6 = i6 + 1) q7[i6] <= q3[5 - i6]; always @(posedge clk) for (i6 = 0; i6 < 3; i6 = i6 + 1) q8[2 * i6] <= q7[i6];
  wire [3:0] k9;
  assign k9[0] = e[4] ^ a5;
  assign k9[3] = (a5 & (~k4[1])) & k9[2];
  assign k9[1] = (sel & q8[2]) | k9[0];
  assign k9[2] = a2 | k9[1];
  reg a10 = 0; always @(posedge clk2) a10 = ~a10;
  reg [5:0] q11 = 6'd63;
  always_ff @(posedge a5 iff k9[3]) q11 <= (q1 | d);
  assign o = {q1, q3, q7, q8, q11}; assign p = {en, sel, a2, k4[1], k4[3], a5, k9[1], k9[3], a10};
endmodule
