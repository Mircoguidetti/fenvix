//--- pk1
module t(input clk, input [2:0] a, input [3:0] d, input [7:0] c, output logic [31:0] q); logic [3:0][7:0] m [8]; always @(posedge clk) begin for (int i=0;i<4;i++) if (d[i]) m[a][i] <= c + i; q <= m[a]; end endmodule
//--- pk2
module t(input clk, input [4:0] a, input [3:0] w, input [3:0] d, input [7:0] c, output logic [31:0] q); logic [3:0][7:0] m [8]; always @(posedge clk) begin for (int i=0;i<4;i++) if (d[i]) m[3'($signed(a) - $signed(w))][i] <= c; q <= m[c[2:0]]; end endmodule
//--- pk3
module t(input clk, input [4:0] a, input [3:0] w, input [3:0] d, input [7:0] c, output logic [31:0] q); logic [3:0][7:0] m [8]; always @(posedge clk) begin for (int i=0;i<4;i++) if (d[i]) m[a[2:0]-w[2:0]][i] <= c; q <= m[c[2:0]]; end endmodule
//--- pk4
module t(input clk, input signed [4:0] a, input signed [3:0] w, output [2:0] x, output [2:0] y); assign x = 3'(a - w); assign y = 3'($signed({1'b0,a}) - w); endmodule
