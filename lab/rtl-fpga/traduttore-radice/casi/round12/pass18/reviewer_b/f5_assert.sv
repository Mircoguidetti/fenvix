module t_f5(input clk, output logic [7:0] cnt); logic [1:0] n; always_ff @(posedge clk) n <= n + 1; wire v = n[0];
 always_ff @(posedge clk) if (v) assert (n != 2'd3); else cnt <= cnt + 1; endmodule
