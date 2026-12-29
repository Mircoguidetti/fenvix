module f1(input logic [15:0] g, input logic signed [2:0] e, output logic [15:0] y); always_comb begin y = 0; y[g & e] = 1; end endmodule
module f2(input logic signed [7:0] x, input logic [7:0] y, output logic [15:0] z); assign z = y + 16'(x ** 2); endmodule
