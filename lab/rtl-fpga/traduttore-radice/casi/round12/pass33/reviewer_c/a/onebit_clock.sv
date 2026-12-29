module s(input clk, input d, output logic q); always_ff @(posedge clk) q <= q ^ d; endmodule
module t(input clk, input d, output logic [3:0] r, r2); logic w = 1'b1; s u(.clk, .d, .q(w)); always_ff @(posedge w) r <= r + 1; always_ff @(negedge w) r2 <= r2 + 1; endmodule
