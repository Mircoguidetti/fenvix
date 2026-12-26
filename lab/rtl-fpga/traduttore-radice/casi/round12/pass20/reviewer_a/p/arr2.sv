module u(input [7:0] y [3:0], output [31:0] z); assign z = {y[3], y[2], y[1], y[0]}; endmodule
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [7:0] x [0:3]; always_comb begin x[0] = a; x[1] = b; x[2] = s; x[3] = q; end u u(x, o); assign e = {a, b, s, q};
endmodule
