module t_glitch(input clk, input d, output logic [7:0] n); logic q; initial n = 0; always_ff @(posedge clk) q <= d; wire p = q & ~d; always_ff @(posedge p) n <= n + 1; endmodule
