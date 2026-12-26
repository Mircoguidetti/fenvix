module a5(input clk, input [2:0] n, input [7:0] d, output logic [3:0][4:0] b);
  for (genvar g = 0; g < 4; g++) always_ff @(posedge clk) case (n) 0,1,2,3,4: b[g][n] <= d[g]; default: ; endcase
endmodule
