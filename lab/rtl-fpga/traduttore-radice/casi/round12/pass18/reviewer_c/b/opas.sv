module t(input clk, input signed [7:0] a, input [2:0] n, output logic signed [7:0] x, y, output logic [7:0] z);
 always_ff @(posedge clk) begin automatic logic signed [7:0] k = a; k >>>= n; x <= k; k *= 3; k -= n; y <= k; end
 always_comb begin z = a; z[5:2] += n; z[1:0] ^= n; z[7] |= n[0]; end endmodule
