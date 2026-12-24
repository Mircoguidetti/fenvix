
module case_10307840(input clk, input clk2, input clk3, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [35:0] o, output [5:0] p, output logic [5:0] o_v8 [0:3]);
  reg f1; always @(posedge clk or negedge rst_n) if (!rst_n) f1 <= 1; else f1 <= d[0];
  reg [5:0] q2 = 5, q3 = 9; always @(posedge clk) if (sel) {q2, q3} = {q3, q2}; else {q2[2:0], q3} = {q3[4:2], (e ^ 6'd0)};
  reg a4 = 0; reg [5:0] q5; always @(posedge clk) begin a4 = d[2]; q5 <= (d - e); end
  reg [5:0] q6 = 6'd63;
  always @(posedge a4 or negedge rst_n) if (!rst_n) q6 <= 6'd63; else q6 <= (q6 - q2);
  wire [3:0] k7;
  assign k7[0] = (f1 | sel) & sel;
  assign k7[2] = sel | k7[1];
  assign k7[1] = q6[2] | k7[0];
  assign k7[3] = q2[2] & k7[2];
  reg [5:0] v8 [0:3], v8_d [0:3]; always_comb begin v8_d = v8; if ((~a4)) v8_d[q5[1:0]] = v8_d[q5[1:0]] + 1; if ((~sel)) v8_d[e[1:0]] = d; end
  always_ff @(posedge a4 or negedge rst_n) if (!rst_n) v8 <= '{default: 0}; else v8 <= v8_d; assign o_v8 = v8;
  reg [5:0] q9 = 6'h2a;
  always @(posedge a4 or negedge rst_n) if (!rst_n) q9 <= 6'd5; else if (k7[1]) q9 <= q2;
  assign o = {q2, q3, q5, q6, v8[0], q9}; assign p = {en, sel, f1, a4, k7[1], k7[3]};
endmodule
