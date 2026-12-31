module t(input clk, rst_n, set_n, input [3:0] a, output logic [3:0] q); always_ff @(posedge clk or negedge rst_n or negedge set_n) if (!rst_n) q<='0; else if (!set_n) q<='1; else q<=a; endmodule
