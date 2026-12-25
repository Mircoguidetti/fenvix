module t(input clk, input a, output logic y); always_ff @(posedge clk) y <= #1 a; endmodule
