
module case_10102790(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [41:0] o, output [5:0] p);
  reg [5:0] q1;
  always @(posedge clk2 or negedge rst_n) if (!rst_n) q1 <= 6'h2a; else if (sel) q1 <= (e - 6'd63);
  reg a2 = 0; reg [5:0] q3; always @(posedge clk2) begin a2 = (en | en); q3 <= (q1 ^ q1); end
  reg [5:0] t4; always @(posedge clk) t4 = e;
  reg [5:0] t5; always @(posedge clk) t5 = (t4 - 6'h2a);
  wire [3:0] k6;
  assign k6[0] = sel ^ t5[0];
  assign k6[1] = q3[3] ^ k6[0];
  assign k6[3] = sel ^ k6[2];
  assign k6[2] = en | k6[1];
  reg [5:0] l7; always_latch if (!rst_n) l7 = 6'd5; else if (!clk) l7 = (sel ? d : q1);
  reg a8 = 0; reg [5:0] q9; always @(posedge clk2) begin a8 = en; q9 <= (q3 & q1); end
  reg [5:0] q10;
  always @(posedge clk2) if (!rst_n) q10 <= 6'h2a; else q10 <= q3;
  assign o = {q1, q3, t4, t5, l7, q9, q10}; assign p = {en, sel, a2, k6[1], k6[3], a8};
endmodule
