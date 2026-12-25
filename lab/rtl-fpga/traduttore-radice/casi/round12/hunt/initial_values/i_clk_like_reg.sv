module i_clk_like_reg(input clk, output logic t, output logic [3:0] n); initial t = 1'b1; always_ff @(posedge clk) t <= ~t; initial n = 7; always_ff @(posedge t) n <= n + 1; endmodule
