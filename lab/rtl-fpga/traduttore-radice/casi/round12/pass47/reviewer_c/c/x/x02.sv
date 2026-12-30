module x02 (input logic clk, rst, input logic [15:0] d, input logic [1:0] s, output logic [15:0] q, output logic [15:0] r, output logic eq, output logic [3:0][15:0] o);
  logic [15:0] p [8], z [8]; logic [15:0] m [2][3][4];
  always_ff @(posedge clk) if (rst) begin p <= '{default: '0}; z <= '{0: 16'h1, 3: 16'h7, default: 16'h2}; end else begin p[0] <= d; p[1:7] <= p[0:6]; z[4:7] <= p[0:3]; m[0][s % 3] <= '{d, d + 1, d + 2, d + 3}; m[1] <= m[0]; end
  assign q = p[7]; assign r = z[{1'b1, s}]; assign eq = p[0:3] == z[4:7]; always_comb for (int i = 0, j = 3; i < 4; i++, j--) o[i] = m[1][s % 3][j];
endmodule
