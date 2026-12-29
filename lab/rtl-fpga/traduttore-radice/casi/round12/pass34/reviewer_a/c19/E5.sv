module t(input clk, input signed [2:0] n, input d, output logic [7:-8] q); logic [7:-8] z; always_comb begin z = 0; z[n] = d; end always_ff @(posedge clk) q <= z; endmodule
