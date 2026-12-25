module t(input clk, input rst_n, set_n, output logic y); always @(posedge clk or negedge rst_n or negedge set_n) if (!rst_n) y <= 0; else if (!set_n) y <= 1; else y <= ~y; endmodule
