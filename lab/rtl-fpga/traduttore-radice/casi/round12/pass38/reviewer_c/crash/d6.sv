module st(input logic clk, input logic [7:0] i, output logic [7:0] o); always_ff @(posedge clk) o <= i; endmodule
module d6 #(parameter N=80)(input logic clk, input logic [7:0] a, input logic [6:0] s, output logic [7:0] y);
  logic [7:0] d [N+1]; assign d[0] = a; for (genvar i=0;i<N;i++) st u(clk, d[i], d[i+1]); assign y = d[s];
endmodule
