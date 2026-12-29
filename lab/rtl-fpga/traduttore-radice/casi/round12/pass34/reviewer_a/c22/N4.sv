module t(input clk, input [1:0] a, input [5:0] d, input e, output [5:0] q, output [2:0] s);
 reg [5:0] m [0:3]; always @(posedge clk) m[a] = d; reg en = 0; always @(posedge clk) en <= ~en;
 reg [5:0] l; always @* if (en) l = m[a]; assign q = l; wire [3:0] c; assign c[0] = e; for (genvar i=0;i<3;i++) assign {c[i+1], s[i]} = l[i] + m[a][i] + c[i];
endmodule
