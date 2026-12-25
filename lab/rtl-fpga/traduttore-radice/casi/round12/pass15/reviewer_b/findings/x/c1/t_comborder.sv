module t_comborder(input clk, input a, b, output logic [3:0] n); wire c = a & b; initial n = 0; always @(posedge c) n <= n + 1; endmodule
