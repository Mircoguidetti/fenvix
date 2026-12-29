module t(input clk, clk2, input [1:0] a, input [5:0] d, output [5:0] q);
 reg [5:0] m [0:3]; always @(posedge clk) m[a] = d;
 reg en = 0; always @(posedge clk2) en <= ~en;
 reg [5:0] l [0:1]; always @* if (en) l[0] = m[a]; always @* if (!en) l[1] = l[0]; assign q = l[1];
endmodule
