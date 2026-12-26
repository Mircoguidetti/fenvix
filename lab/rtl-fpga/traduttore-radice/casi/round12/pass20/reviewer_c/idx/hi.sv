module c(input [2:0] j, output [7:0] o); logic [7:0] m [8]; assign o = m[j]; endmodule 
module t_hi(input clk, input [2:0] i, j, input [7:0] d, output logic [7:0] o); c u(j, o); always_ff @(posedge clk) u.m[i+1] <= d; endmodule
