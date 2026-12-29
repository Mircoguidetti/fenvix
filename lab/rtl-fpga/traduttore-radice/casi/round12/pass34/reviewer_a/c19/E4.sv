module t(input clk, input signed [2:0] n, input [1:0] d, output logic [9:2][1:0] q); logic [9:2][1:0] z; always_comb begin z = 0; z[n*2] = d; end always_ff @(posedge clk) q <= z; endmodule
