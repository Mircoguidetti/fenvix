
module t_tko(input clk, input [2:0] i, j, input [7:0] d, output logic [7:0] o); logic [7:0] m [8]; assign o = m[j]; task automatic f(input [7:0] a, output [7:0] y); y = a ^ 3; endtask always_ff @(posedge clk) f(d, m[i+1]); endmodule
