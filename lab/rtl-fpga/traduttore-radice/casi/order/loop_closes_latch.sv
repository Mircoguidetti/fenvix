module loop_closes_latch(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [47:0] o, output [4:0] p);
  assign h2 = (~sel) | h1;
  assign h1 = en & h2;
  reg [5:0] q5 = 6'd5;
  always @(negedge clk or negedge rst_n) if (!rst_n) q5 <= 6'd63; else if (h2) q5 <= (q5 + 6'd0); else q5 <= (q5 - e);
  reg [5:0] l7; always @* if (!h1) l7 = (e ^ q5);
  reg [2:0] a11_n = 0; always @(posedge clk or negedge rst_n) if (!rst_n) a11_n = 0; else a11_n = a11_n + 1; wire a11 = a11_n[1];
  assign o = {l7}; assign p = {sel, h1, h2, a11};
endmodule
