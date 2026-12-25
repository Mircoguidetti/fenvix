module t(input clk, input a, output logic y); always_ff @(posedge clk or posedge a) if (a) y <= 0; else y <= ~y; endmodule
