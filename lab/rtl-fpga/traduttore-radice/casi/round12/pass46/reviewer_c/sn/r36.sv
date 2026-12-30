module r36(input clk, rst_n, input d, output logic [3:0] q); always_ff @(posedge clk or negedge rst_n) if (~rst_n) q <= 4'b1010; else q <= {q, d}; endmodule
