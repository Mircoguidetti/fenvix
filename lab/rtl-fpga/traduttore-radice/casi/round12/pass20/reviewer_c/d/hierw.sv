module c(input clk, output logic [7:0] o); logic [7:0] cfg; always_ff @(posedge clk) o <= o + cfg; endmodule
module t_hierw(input clk, input [7:0] a, output [7:0] o); c u(clk, o); assign u.cfg = a ^ 8'h55; endmodule
