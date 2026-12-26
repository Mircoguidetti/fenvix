// two-dim port arrays, slices with signed idx, negative ranges
module t(input clk, input signed [2:0] i, input [1:0] j, input [7:0] d, output logic [7:0] q, output logic [3:0] n, output logic b);
  logic [7:0] m [-4:3]; logic [3:-4] v; logic [0:3][1:-2] p;
  always_ff @(posedge clk) begin m[i] <= d; v[i] <= d[0]; p[j][1] <= d[1]; p[j][-2 +: 2] <= d[3:2]; if (i < 0) p[j][i[0]] <= d[4]; end
  assign q = m[i]; assign n = p[j]; assign b = v[i];
endmodule
