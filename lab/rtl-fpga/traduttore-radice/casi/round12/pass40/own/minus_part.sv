module e1(input logic [2:0] i, input logic [2:0] d, output logic [15:0] y); always_comb begin y = 0; y[(i * 8) -: 3] = d; end endmodule
module e2(input logic [2:0] i, input logic [2:0] d, output logic [15:0] y); always_comb begin y = 0; y[(i * 2) -: 3] = d; end endmodule
module e3(input logic signed [2:0] i, input logic [2:0] d, output logic signed [15:0] y); always_comb begin y = 0; y[(i[2:0] * 8) -: 3] = d; end endmodule
module e4(input logic [2:0] i, input logic [15:0] d, output logic [2:0] y); assign y = d[(i * 2) -: 3]; endmodule
module e5(input logic signed [31:0] i, input logic [2:0] d, output logic [15:0] y); always_comb begin y = 0; y[(i[2:0] * 8) -: 3] = d; end endmodule
