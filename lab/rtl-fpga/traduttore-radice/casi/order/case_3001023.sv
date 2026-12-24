module case_3001023(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [41:0] o, output [4:0] p);
  reg [5:0] t3; always @(posedge clk) t3 = (t3 & 6'd0);
  wire [5:0] w5 = t3;
  assign h9 = w5[5] | h8;
  assign h8 = sel & h9;
  reg [5:0] q10;
  always @(posedge clk or negedge rst_n) if (!rst_n) q10 <= 6'd63; else if (h9) q10 <= (q10 | d);
endmodule
