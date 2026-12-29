module sb(input logic [7:0] a, output logic [7:0] y); assign y=a; endmodule
module bb7(input logic clk, input logic [7:0] a[4], output logic [7:0] q); logic [7:0] w[4]; sb u[4](a, w); always_ff @(posedge clk) q<=w[0]^w[1]^w[2]^w[3]; endmodule
