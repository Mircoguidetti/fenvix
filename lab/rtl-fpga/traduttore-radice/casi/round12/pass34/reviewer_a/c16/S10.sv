module t(input clk, input [2:0] n, input d, output logic [7:-8] q); always_ff @(posedge clk) q[$signed(n)] <= d; endmodule
