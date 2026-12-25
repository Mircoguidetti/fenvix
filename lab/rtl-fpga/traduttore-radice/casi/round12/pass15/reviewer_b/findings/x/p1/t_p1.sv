module t_p1(input clk, input [3:0] v, input [1:0] i, output logic [3:0] n); initial n = 0; always @(posedge v[i]) n <= n + 1; endmodule //SIM v=2,i=0;i=1;i=0;i=1;v=0;v=2 -> n
