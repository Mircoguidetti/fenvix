module t(input clk, input [7:0] d, output logic [7:0] q); logic s; always_comb begin s = 0; if (d[0]) s = 1; if (d[1]) s = 0; end always_ff @(posedge s) q <= d; endmodule
