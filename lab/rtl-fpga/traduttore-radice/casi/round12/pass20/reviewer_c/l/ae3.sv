module t_ae3(input clk, input a, input [7:0] d, output logic [7:0] n = 0); assert property (@(posedge clk) a |-> d[0]) n <= n + 1; endmodule
