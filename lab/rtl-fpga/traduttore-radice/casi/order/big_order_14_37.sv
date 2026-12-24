module Mu9(input c, input [5:0] x, output [5:0] y, output k);
endmodule
module Mu21(input c, input [5:0] x, output [5:0] y, output k);
endmodule
module big_order_14_37(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [83:0] o, output [19:0] p);
  reg [5:0] t1; always @(posedge clk) t1 = (e[0] ? e : d);
  reg [5:0] q2;
  always @(posedge clk) q2 <= (d[4] ? t1 : t1);
  assign h4 = sel | h3;
  assign h3 = en & h4;
  assign h7 = q2[1] | h6;
  assign h6 = h3 & h7;
  wire [5:0] u9_y; wire u9_k; Mu9 u9(.c(clk), .x(q2), .y(u9_y), .k(u9_k));
  reg a11 = 0; always @(posedge clk or negedge rst_n) if (!rst_n) a11 = 0; else if (((en ^ h4) ^ u9_y[5])) a11 = ~a11;
  reg [5:0] q15;
  assign h18 = d[3] & h19;
  assign h19 = h6 | h18;
  wire [5:0] u21_y; wire u21_k; Mu21 u21(.c(a11), .x(u9_y), .y(u21_y), .k(u21_k));
  reg f23 = 0; always @(posedge a11 or negedge rst_n) if (!rst_n) f23 <= 1; else f23 <= (~h18);
endmodule
