module r_iff(input clk, rst, en, input [3:0] d, output logic [3:0] q); always @(posedge clk iff en or posedge rst) if (rst) q <= 0; else q <= q + d; endmodule
