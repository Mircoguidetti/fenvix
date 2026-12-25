module k_vector_clk(input ck, input [3:0] d, output logic [3:0] q); wire [2:0] v = {d[0], 1'b0, ck}; always @(posedge v) q <= q + d; endmodule
