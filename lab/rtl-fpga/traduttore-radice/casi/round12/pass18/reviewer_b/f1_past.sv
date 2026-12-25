// edge detector, one per lane: rises on lane 0 only
module t_f1(input clk, output logic [1:0] y); logic [2:0] n; always_ff @(posedge clk) n <= n + 1; wire [1:0] btn = {1'b0, n[1]};
 for (genvar i = 0; i < 2; i++) begin : lane wire b = btn[i]; always_ff @(posedge clk) y[i] <= $fell(b); end endmodule
