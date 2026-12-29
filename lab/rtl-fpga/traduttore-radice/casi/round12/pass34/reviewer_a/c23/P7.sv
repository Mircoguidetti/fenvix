module t(input clk, input e, input [7:0] d, output [7:0] o);
 parameter W=3; reg [6:0] m [0:3]; genvar g; for (g=0; g*W<7; g=g+1) begin always @(posedge clk) if (e) m[d[6:5]][g*W +: W] <= d[g +: W]; end assign o = m[d[4:3]];
endmodule
