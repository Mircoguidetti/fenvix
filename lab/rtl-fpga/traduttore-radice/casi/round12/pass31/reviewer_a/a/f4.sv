module t(input clk, input [4:0] a, input we, input [31:0] d, output logic [31:0] q, q2);
  logic [31:0] y [31:1]; logic [31:0] x [1:31];
  always_ff @(posedge clk) if (we && a != 0) y[a] <= d;
  always_ff @(posedge clk) if (we && |a) x[a] <= d;
  assign q = a == 0 ? 0 : x[a]; assign q2 = |a ? y[a] : 0;
endmodule
