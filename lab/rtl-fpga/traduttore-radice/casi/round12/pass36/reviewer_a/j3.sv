// pipeline of instances through unpacked array: x[0:N-1] -> x[1:N]
module c(input logic clk, input logic [7:0] a, output logic [7:0] o); always_ff @(posedge clk) o<=a+1; endmodule
module j3 #(parameter N=4)(input logic clk, input logic [7:0] a, output logic [7:0] q); logic [7:0] x[N+1]; assign x[0]=a, q=x[N]; c u[N](.clk,.a(x[0:N-1]),.o(x[1:N])); endmodule
