module t(input clk, clk2, input [1:0] a, input [5:0] d, input e, output [5:0] q, output p);
 reg [5:0] m [0:3]; always @(posedge clk) m[a] = d;
 reg en = 0; always @(posedge clk2) en <= ~en;
 reg [5:0] l; always @* if (en) l = m[a]; assign q = l;
 reg x = 0; always @(posedge clk2) x = ~x; assign p = x;
endmodule
