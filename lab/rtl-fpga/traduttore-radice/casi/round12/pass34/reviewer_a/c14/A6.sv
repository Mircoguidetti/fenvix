module t(input clk, input [1:0] a, input [5:0] d, output [5:0] q);
 reg [5:0] m [0:3]; always @(posedge clk) m[a] = d;
 reg [2:0] n = 0; always @(posedge clk) n = n + 1; reg en = 0; always @(posedge clk) en <= ~en;
 reg [5:0] w; always @(posedge n[1]) w <= w + d;
 reg [5:0] l; always @* if (en) l = m[a]; assign q = l ^ w;
endmodule
