module sb(input logic clk, input logic [7:0] a, output logic [7:0] y); always_ff @(posedge clk) y<=a; endmodule
module ba1(input logic clk, input logic [7:0] a, output logic [7:0] q); logic [7:0] s[4]; sb u0(clk,a,s[0]); sb u[1:3](.clk,.a(s[0:2]),.y(s[1:3])); assign q=s[3]; endmodule
