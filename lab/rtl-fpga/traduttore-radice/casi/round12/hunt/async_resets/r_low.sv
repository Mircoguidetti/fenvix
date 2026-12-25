module r_low(input clk, rst_n, input [3:0] d, output logic [3:0] q); always_ff @(posedge clk or negedge rst_n) if (!rst_n) q <= 4'h9; else q <= q + d; endmodule
