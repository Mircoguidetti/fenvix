module t(input clk, input ld, input [3:0] d, output logic [3:0] y); always_ff @(posedge clk or posedge ld) if (ld) y <= d; else y <= y + 1; endmodule
