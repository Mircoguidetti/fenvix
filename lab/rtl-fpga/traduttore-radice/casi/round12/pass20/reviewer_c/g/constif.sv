module c #(parameter W = 4)(input clk, input [7:0] a, output logic [7:0] o); wire [W-1:0] k = '1; always_ff @(posedge clk iff k[2 +: 3] == 3'b011) o <= a; endmodule
module t_constif(input clk, input [7:0] a, output logic [7:0] o, p); c u(clk, a, o); c #(8) v(clk, a, p); endmodule
