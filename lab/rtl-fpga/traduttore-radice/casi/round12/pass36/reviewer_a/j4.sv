module c(input logic clk, input logic [7:0] a, output logic [7:0] o); always_ff @(posedge clk) o<=a+1; endmodule
module j4 #(parameter N=4)(input logic clk, input logic [7:0] a[N], output logic [7:0] q[N]); c u[N/2](.clk,.a(a[0:1]),.o(q[0:1])); c v[N/2](.clk,.a(a[2:3]),.o(q[2:3])); endmodule
