module t(input clk, input rs, st, input [3:0] d, output logic [3:0] y); always_ff @(posedge clk or posedge rs or negedge st) if (rs) y <= 0; else if (!st) y <= '1; else y <= d; endmodule
