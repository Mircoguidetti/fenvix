module e3(input clk, input [2:0] i, j, input [7:0] a, b, input en, output logic [5:0][2:0][3:0] q);
  always_ff @(posedge clk) if (en) q[i][0] <= a[3:0]; else q[i][1] <= b[3:0];
  always_ff @(posedge clk) q[j][2] <= b[3:0];
endmodule
