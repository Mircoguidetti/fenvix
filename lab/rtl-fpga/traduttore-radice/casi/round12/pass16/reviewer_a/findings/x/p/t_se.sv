module t_se(input clk, input [2:0] i, input [7:0] d, output logic [3:0] o); assign o = d[i +: 4]; endmodule
