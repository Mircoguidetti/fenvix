module t(input clk, input a, output logic y); always_ff @(posedge clk) ; always_comb begin end always_ff @(posedge clk) if (a) ; else y <= ~y; endmodule
