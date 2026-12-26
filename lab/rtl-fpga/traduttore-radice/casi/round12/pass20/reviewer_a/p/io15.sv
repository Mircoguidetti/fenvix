module u(input [23:0] p, output [31:0] q); assign q = p; endmodule
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
u i(.p(~a), .q(o)); assign e = {16'hff, ~a};
endmodule
