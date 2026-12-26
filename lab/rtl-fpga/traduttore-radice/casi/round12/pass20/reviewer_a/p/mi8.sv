interface I; logic [7:0] x; endinterface module u(I i [1:0], output [31:0] y); assign y = {i[1].x, i[0].x}; endmodule
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
I i[2:0](); for (genvar k = 0; k < 3; k++) assign i[k].x = a + k; u n(.i(i[2:1]), .y(o)); assign e = {8'(a + 2), 8'(a + 1)};
endmodule
