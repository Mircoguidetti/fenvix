module a_foreach(input clk, input [3:0][7:0] d, output logic [7:0] s, output logic [3:0] z);
  logic [7:0] m [2:0][1:0];
  always_ff @(posedge clk) foreach (m[i, j]) m[i][j] <= d[i] + 8'(j);
  always_comb begin s = 0; foreach (m[i, j]) s ^= m[i][j]; foreach (d[i]) z[i] = &d[i][3:0]; end
endmodule
