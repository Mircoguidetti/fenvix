module a4(input clk, input [31:0] a, b, input signed [15:0] m [4], input [1:0] i, j, input [4:0] sh, output logic [63:0] p, q, output logic [39:0] r, output logic [32:0] t, output logic [15:0] g, output logic [47:0] w);
 always_ff @(posedge clk) begin p <= a * b; q <= 64'(a) * b; r <= m[i] - m[j]; t <= a - b; g <= (m[i] - m[j]) >> sh; w <= {m[i] < m[j], 47'(m[i]*m[j])}; end endmodule
