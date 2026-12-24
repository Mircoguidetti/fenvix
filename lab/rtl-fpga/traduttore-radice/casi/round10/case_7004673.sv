module case_7004673(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [47:0] o, output [2:0] p);
  reg f1 = 1; always @(posedge clk or negedge rst_n) if (!rst_n) f1 <= 0; else f1 <= (~en);
  reg [5:0] q2;
  always @(posedge clk) if (en) q2 <= (d ^ 6'h2a);
  reg [5:0] q3;
  always_ff @(posedge clk iff (sel & en)) q3 <= (d ^ d);
  reg [5:0] s4; always @(d) s4 = d ^ d;
  reg [5:0] s5; always @(s4) s5 = s4 ^ d;
  wire [5:0] w6 = e;
  wire [5:0] w7 = q2;
  reg [5:0] q8 = 6'd5;
  always @(negedge clk or negedge rst_n) if (!rst_n) q8 <= 6'h2a; else q8 <= (d + w6);
  reg [5:0] q9 = 6'd0;
  always_ff @(negedge clk2 iff (en & (~en))) q9 <= (q8 & 6'd63);
  assign o = {q2, q3, s4, s5, w6, w7, q8, q9}; assign p = {en, sel, f1};
endmodule
