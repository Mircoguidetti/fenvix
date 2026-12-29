module a1(input logic signed [2:0] p, input logic [2:0] y, input logic c, output logic [6:2] v); logic signed [2:0] z [2]; assign z[0] = p; assign z[1] = y; always_comb begin v = 0; v[z[c]] = 1; end endmodule
module a2(input logic signed [2:0] p, output logic [6:2] v); always_comb begin v = 0; v[p] = 1; end endmodule
module a3(input logic [7:0] u, output logic [6:2] v); always_comb begin v = 0; v[$signed($signed(u[2:0]))] = 1; end endmodule
module a4(input logic [7:0] u, output logic [6:2] v); always_comb begin v = 0; v[$signed(u[2:0])] = 1; end endmodule
module a5(input logic [7:0] i, output logic [7:0][1:0] v); always_comb begin v = 0; v[signed'(3'(i))][0] = 1; end endmodule
