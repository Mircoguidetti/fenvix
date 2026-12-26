
module kr #(parameter logic [0:3] C = 0)(input clk, input [3:0] a, output logic [3:0] o); always_ff @(posedge clk) o <= a & C; endmodule
module t_vec(input clk, input [3:0] a, output logic [3:0] y1, output logic [3:0] e1); kr #(.C('{1, 1, 0, 0})) k(clk, a, y1); always_ff @(posedge clk) e1 <= a & 4'b1100; endmodule
