module t(input clk, input [2:0] a, input [7:0] d, output logic q, q2);
  logic [7:1] y;
  always_ff @(posedge clk) y <= d[7:1];
  assign q = (a != 0) ? y[a] : 1'b0;
  assign q2 = a == 0 ? 0 : y[a];
endmodule
