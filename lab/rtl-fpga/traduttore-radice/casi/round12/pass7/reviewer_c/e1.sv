module e1(input clk, input [2:0] i, j, input [7:0] a, b, input en, output logic [63:0] q);
  always_ff @(posedge clk) if (en) q[{i,1'b0,2'b00} +: 4] <= a[3:0];
  always_ff @(posedge clk) q[{j,1'b1,2'b00} +: 4] <= b[3:0];
endmodule
