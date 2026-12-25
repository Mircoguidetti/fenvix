module t(input clk, input [2:0] a, input [7:0] d, output logic [7:0] o);
logic [7:0] m[8][4];
always @(posedge clk) begin for (int i=0;i<8;i++) for (int j=0;j<4;j++) if (d[i]) m[i][j] <= d+8'(i*j); m[a] <= m[a+1]; o <= m[a][d[1:0]]; end endmodule
