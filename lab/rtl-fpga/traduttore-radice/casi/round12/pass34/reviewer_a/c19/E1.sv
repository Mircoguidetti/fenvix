module t(input clk, input signed [3:0] m, input d, output logic [7:-8] q); logic [7:-8] z; always_comb begin z = 0; z[3'(m)] = d; end always_ff @(posedge clk) q <= z; endmodule
