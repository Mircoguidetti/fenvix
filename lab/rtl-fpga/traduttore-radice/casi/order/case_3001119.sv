module case_3001119(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [17:0] o, output [5:0] p);
  reg [5:0] t1; always @(posedge clk or negedge rst_n) if (!rst_n) t1 = 6'd0; else t1 = (d | e);
  reg f3 = 0; always @(posedge clk or negedge rst_n) if (!rst_n) f3 <= 0; else f3 <= d[1];
  assign h4 = t1[3] & h5;
  assign h5 = f3 | h4;
  reg [5:0] ram6 [0:3]; wire [2:0] ram6_a = (h4 ? t1 : t1); wire [2:0] ram6_b = (sel ? e : e); wire [5:0] ram6_d = (t1 ^ d); wire [5:0] ram6_e = (d & e); reg [5:0] rd7;
  integer ram6_ia; always @(posedge clk2) begin if ((~h4)) for (ram6_ia = 0; ram6_ia < 3; ram6_ia = ram6_ia + 1) ram6[ram6_a][ram6_ia * 2 +: 2] <= ram6_d[ram6_ia * 2 +: 2]; rd7 <= ram6[ram6_a]; end
endmodule
