
module case_10303366(input clk, input clk2, input clk3, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [29:0] o, output [4:0] p);
  reg [5:0] z1; always @(posedge clk) if (sel) z1 <= (d - e); else z1 = d;
  reg [5:0] l2; always @* if (sel) l2 = (e - d);
  reg [5:0] q3 = 6'd0;
  always @(posedge clk or negedge rst_n) if (!rst_n) q3 <= 6'd5; else q3 <= d;
  reg [5:0] z4; always @(posedge clk2) if (e[5]) z4 <= (l2 & 6'd0); else z4 = (l2 + 6'd0);
  reg [5:0] q5 = 6'd63;
  always @(negedge clk2) if (l2[0]) q5 <= (q3 + 6'd63);
  reg [1:0] r6_s; always @(posedge clk or negedge rst_n) if (!rst_n) r6_s <= 0; else r6_s <= {r6_s[0], 1'b1}; wire r6 = r6_s[1];
  reg [2:0] a7_n = 0; always @(posedge clk2 or negedge rst_n) if (!rst_n) a7_n = 0; else a7_n = a7_n + 1; wire a7 = a7_n[1];
  reg f8; always @(posedge clk or negedge rst_n) if (!rst_n) f8 <= 0; else f8 <= ((sel | (a7 ^ a7)) | en);
  reg f9 = 1; always @(posedge clk or negedge r6) if (!r6) f9 <= 0; else f9 <= (~a7);
  reg [5:0] q10;
  always @(negedge clk) if (e[1]) q10 <= l2;
  assign o = {l2, q3, z4, q5, q10}; assign p = {en, sel, a7, f8, f9};
endmodule
