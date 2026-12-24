module case_3001096(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [29:0] o, output [5:0] p);
  reg a1 = 0; always @(posedge clk) a1 = ~a1;
  reg f3 = 0; always @(posedge clk or negedge rst_n) if (!rst_n) f3 <= 0; else f3 <= (a1 ^ sel);
  assign h8 = a1 & h9;
  assign h9 = f3 | h8;
  reg [5:0] q10;
  assign o = {q10}; assign p = {h9};
endmodule
