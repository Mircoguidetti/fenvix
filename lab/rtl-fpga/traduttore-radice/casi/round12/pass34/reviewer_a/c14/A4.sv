module t(input clk, clk2, rst_n, input [1:0] a, input [5:0] d, input e, output [5:0] q);
 reg [5:0] m [0:3]; always @(posedge clk) m[a] = d;
 reg en = 0; always @(posedge clk2 or negedge rst_n) if (!rst_n) en <= 0; else en <= ~en;
 reg [5:0] l; always @* if (en) l = m[a]; assign q = l;
endmodule
