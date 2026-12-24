
module case_10101862(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [35:0] o, output [5:0] p);
  reg [5:0] m1; always @(posedge clk) if (e[5]) m1[3:0] <= (d ^ 6'h2a); always @(posedge clk2) if (en) m1[5:2] <= (d ^ 6'd63);
  wire h2, h3;
  assign h2 = ((~en) | m1[1]) & h3;
  assign h3 = (d[1] & en) | h2;
  reg [1:0] r4_s; always @(posedge clk or negedge rst_n) if (!rst_n) r4_s <= 0; else r4_s <= {r4_s[0], 1'b1}; wire r4 = r4_s[1];
  reg [5:0] t5; always @(posedge clk) t5 = e;
  reg a6 = 0; reg [5:0] q7; always @(posedge clk) begin a6 = h3; q7 <= m1; end
  reg [5:0] q8;
  always @(posedge clk2 or negedge rst_n) if (!rst_n) q8 <= 6'd63; else q8 <= e;
  reg [5:0] q9;
  always @(posedge clk or negedge rst_n) if (!rst_n) q9 <= 6'h2a; else q9 <= (q9 ^ 6'd5);
  reg f10 = 1; always @(negedge clk2) f10 <= d[3];
  reg [5:0] q11;
  always @(negedge a6 or negedge rst_n) if (!rst_n) q11 <= 6'd5; else q11 <= q11;
  assign o = {m1, t5, q7, q8, q9, q11}; assign p = {en, sel, h2, h3, a6, f10};
endmodule
