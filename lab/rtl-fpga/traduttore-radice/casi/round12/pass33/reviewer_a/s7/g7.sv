module s(input clk, input logic e = 1'b1, output logic q); always_latch if (clk) q = e; endmodule
module m(input clk, input logic e, output logic q); s u(clk, e, q); endmodule
module t(input clk, input d, output y); logic w; always_ff @(negedge clk) w <= d; m u(clk, w, y); endmodule
