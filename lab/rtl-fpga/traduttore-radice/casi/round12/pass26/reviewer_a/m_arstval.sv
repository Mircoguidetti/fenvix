module arstval(input clk, ld, input [3:0] d, output logic [3:0] q); always_ff @(posedge clk or posedge ld) if (ld) q <= d; else q <= q + 1; endmodule
