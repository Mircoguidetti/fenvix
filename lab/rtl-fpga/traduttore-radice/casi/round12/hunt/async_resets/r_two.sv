module r_two(input clk, r1, s1, input [3:0] d, output logic [3:0] q); always_ff @(posedge clk or posedge r1 or posedge s1) if (r1) q <= 0; else if (s1) q <= 4'hf; else q <= d; endmodule
