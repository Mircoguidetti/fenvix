module s4(input clk, input [1:0] w, input [1:0] a, input [7:0] d, output logic [7:0] q, q2);
 logic [7:0] m [2:0][0:1][300];
 always @(posedge clk) begin if (w == 0) m[1][0] <= '{default: 0}; if (w == 1) m[2] <= '{default: 0}; if (a < 3) m[a][w[0]][{a,d[5:0]}] <= d;
  q <= m[1][w[1]][{a,d[5:0]}]; q2 <= m[2][w[1]][{w,d[5:0]}]; end
endmodule
