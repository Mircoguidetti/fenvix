module srff(input clk, s, r, d, output logic q); always_ff @(posedge clk or posedge r or posedge s) if (r) q <= 0; else if (s) q <= 1; else q <= d; endmodule
