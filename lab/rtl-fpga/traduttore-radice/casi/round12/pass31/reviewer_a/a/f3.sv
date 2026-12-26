module t(input clk, input [4:0] a, input we, input [31:0] d, output logic [31:0] q, q2);
  logic [31:0][31:0] x; logic [31:1][31:0] y;
  always_ff @(posedge clk) if (we) x[a] <= d;
  always_ff @(posedge clk) if (we && a != 0) y[a] <= d;
  assign q = a == 0 ? 0 : x[a]; assign q2 = a == 0 ? 0 : y[a];
endmodule
