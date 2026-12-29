module t(input clk, input signed [2:0] n, input [1:0] d, output logic [3:-4][1:0] q); logic [3:-4][1:0] z; always_comb begin z = 0; z[2'(n)] = d; end always_ff @(posedge clk) q <= z; endmodule
