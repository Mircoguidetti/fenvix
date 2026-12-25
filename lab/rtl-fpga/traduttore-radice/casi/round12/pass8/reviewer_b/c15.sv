module t(input clk, input [3:0] s, input [7:0] a,b, output tri [7:0] o, output logic [7:0] q); bufif1 g[7:0](o,a,s[0]); assign o = s[0]?'z:b; always @(posedge clk) q<=o; endmodule
