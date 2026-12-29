module t(input clk, input signed [3:0] m, input d, output logic [0:15] q); logic [0:15] z; always_comb begin z = 0; z[-m] = d; end always_ff @(posedge clk) q <= z; endmodule
