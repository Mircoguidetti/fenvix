module t(input clk, clk2, rst_n, input [1:0] a, input [5:0] d, input e, output [5:0] q);
 reg [5:0] m [0:3]; always @(posedge clk) m[a] = d;
 reg en = 0; always @(posedge clk2 or negedge rst_n) if (!rst_n) en <= 0; else en <= ~en;
 reg [2:0] n = 0; always @(posedge clk2 or negedge rst_n) if (!rst_n) n = 0; else n = n + 1; wire c4 = n[2]; reg [5:0] w; always_ff @(posedge c4 iff en) w <= w | d;
 reg [5:0] l; always @* if (en) l = m[a]; assign q = l ^ w;
endmodule
