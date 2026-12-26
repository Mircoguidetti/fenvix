module chk(input clk, input [7:0] q, output logic [7:0] c); always_ff @(posedge clk) c <= q; endmodule
module c(input clk, input [7:0] a, output logic [7:0] q); wire [7:0] cc; always_ff @(posedge clk) q <= a + cc; bind c chk k(.clk, .q, .c(cc)); endmodule
module t_bindm(input clk, input [7:0] a, output [7:0] o); c u(clk, a, o); endmodule
