module u(input [7:0] p, output [31:0] q); assign q = p; endmodule
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
u i(.p(-a[3:0]), .q(o)); assign e = 8'(0 - a[3:0]);
endmodule
