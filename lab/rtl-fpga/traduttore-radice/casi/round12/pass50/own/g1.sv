module g1 #(parameter int N = 1) (input logic clk, input logic [N-1:0][31:0] d, output logic [31:0] q);
  if (N == 1) begin : l assign q = d[0]; end else begin : t f #(.P(N/2), .S(-4'sd1)) u (.d(d[0]), .q(q)); end
endmodule
module f #(parameter int P = 3, parameter int S = 4) (input logic [31:0] d, output logic [31:0] q); assign q = d + P + S; endmodule
