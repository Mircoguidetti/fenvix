module m #(int I=0)(input clk, input [3:0] d, output logic [7:0] q); logic [7:0] tab [0:3]; initial for (int i=0;i<4;i++) tab[i] = i*I + 3; always @(posedge clk) begin q <= tab[d[1:0]]; if (I == 2) tab[d[3:2]] <= d; end endmodule
module t(input clk, input [3:0] d, output [7:0] q[3]); for (genvar g=0; g<3; g++) m #(g) u(clk, d, q[g]); endmodule
