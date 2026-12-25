module t_sk(input clk, input [2:0] i, input [7:0] d, output logic [7:0] o); logic [7:0] m [4]; always_ff @(posedge clk) {m[i], o} <= {d, o}; endmodule
