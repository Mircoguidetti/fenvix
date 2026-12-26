module t(input clk, input signed [2:0] i, input [1:0] j, input [7:0] d, output logic [7:0] q, output logic [3:0] n, output logic b);
  logic [7:0] m [-4:3]; logic [3:-4] v; logic [0:3][1:-2] p;
  always_ff @(posedge clk) begin p[j][-2 +: 2] <= d[3:2]; end
  assign q = m[i]; assign n = p[j]; assign b = v[i];
endmodule
