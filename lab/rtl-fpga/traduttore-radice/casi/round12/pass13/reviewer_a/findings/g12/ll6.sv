module ll6(input clk, input [7:0] a, output logic [7:0] y); wire tie1 = 1; wire z0 = 0; logic [7:0] r; logic [7:0] z; integer n;
 initial begin n = 0; while (n < (z0 ? 1000000 : 4)) n = n + 1; r = n; end
 always_ff @(posedge clk or posedge tie1) if (tie1) z <= 3; else z <= a; always_ff @(posedge clk) begin y <= z + r; r <= r + 1; end endmodule
