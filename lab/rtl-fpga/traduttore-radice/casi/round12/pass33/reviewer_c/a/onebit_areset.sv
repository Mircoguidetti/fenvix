module s(input clk, input d, output logic q); always_ff @(posedge clk) q <= d; endmodule
module t(input clk, input d, output logic [3:0] r); logic w = 1'b1; s u(.clk, .d, .q(w)); always_ff @(posedge clk or negedge w) if (!w) r <= 4'd7; else r <= r + 1; endmodule
