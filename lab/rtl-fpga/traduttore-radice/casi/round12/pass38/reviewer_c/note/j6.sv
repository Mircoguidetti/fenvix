module j6(input logic clk, input logic [31:0] a, input logic [2:0] s, input logic [7:0] l, output logic [31:0] y); logic [31:0] cs; always_comb begin cs = 32'(l) | 1; y = (a / cs) << 2; end endmodule
