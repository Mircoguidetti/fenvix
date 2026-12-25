module k_ddr(input clk, input [7:0] d, output logic [7:0] q); always @(posedge clk or negedge clk) q <= {q[6:0], ^d}; endmodule
