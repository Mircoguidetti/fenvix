module k6(input clk, input [3:0] a, output logic [3:0] q);
  logic [3:0] w [2][2]; genvar i,j; generate for (i=0;i<2;i++) for (j=0;j<2;j++) begin if (i==j) assign w[i][j] = 4'd1; else assign w[i][j] = a; end endgenerate
  always_ff @(posedge clk) q <= w[a[0]][a[1]];
endmodule
