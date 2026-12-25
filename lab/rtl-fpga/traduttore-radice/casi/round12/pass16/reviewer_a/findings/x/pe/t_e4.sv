module t_e4(input clk, input [79:0] x, output logic [7:0] o); assign o = x[78+:8]; endmodule
