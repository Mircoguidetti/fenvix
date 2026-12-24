module case_3000109(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [47:0] o, output [4:0] p);
  reg a1 = 0; reg [5:0] q2; always @(posedge clk) begin a1 = (~en); q2 <= e; end
  reg [5:0] m3;  always @(posedge a1) if (d[0]) m3[2] <= e;
  reg f10 = 0; always @(posedge clk or negedge rst_n) if (!rst_n) f10 <= 0; else f10 <= m3[2];
  reg [5:0] m11; always @(posedge clk) if (f10) m11[3:0] <= m3; always @(posedge clk) if (en) m11[2] <= (q2 | 6'h2a);
endmodule
