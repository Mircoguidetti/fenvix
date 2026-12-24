module case_3001220(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [29:0] o, output [6:0] p);
  reg f2 = 1; 
  reg [2:0] a3_n = 0; always @(posedge clk or negedge rst_n) if (!rst_n) a3_n = 0; else a3_n = a3_n + 1; wire a3 = a3_n[1];
  reg a6 = 0; reg [5:0] q7; always @(posedge clk) begin a6 = (~en); q7 <= d; end
  assign h9 = sel & h10;
  assign h10 = a3 | h9;
  reg [5:0] q11;
  assign o = {q11}; assign p = {sel, f2, a3, a6, h9, h10};
endmodule
