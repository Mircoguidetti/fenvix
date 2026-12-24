module e4(input clk, input [2:0] i, j, input [7:0] a, b, input en, output logic [7:0][1:0][3:0] q);
  always_ff @(posedge clk) begin q[i][0] <= a[3:0]; if (en) q[i][0][j[1:0]] <= 1; end
  always_ff @(posedge clk or posedge en) if (en) q[j][1] <= 0; else q[j][1] <= b[3:0];
endmodule
