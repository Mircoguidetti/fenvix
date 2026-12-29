module sb(input logic clk, input logic [7:0] a, output logic [7:0] y); always_ff @(posedge clk) y<=a; endmodule
module ba2(input logic clk, input logic [7:0] a, output logic [7:0] q); logic [3:0][7:0] s; sb u[3:0](.clk,.a({s[2:0],a}),.y(s)); assign q=s[3]; endmodule
