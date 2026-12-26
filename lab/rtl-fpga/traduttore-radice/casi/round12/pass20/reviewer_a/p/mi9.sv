interface I; logic [7:0] x; endinterface module u(I i [0:2], output [31:0] y); assign y = {i[0].x, i[1].x, i[2].x}; endmodule
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
I i[2:0](); for (genvar k = 0; k < 3; k++) assign i[k].x = a + k; u n(.i(i), .y(o)); assign e = {8'(a + 2), 8'(a + 1), a};
endmodule
