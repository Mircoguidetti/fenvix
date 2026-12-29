module t(input clk, output logic y); always_ff @(posedge clk) y <= ~y; endmodule
