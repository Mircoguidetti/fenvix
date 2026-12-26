module c #(parameter A = 8'd1, parameter B = 8'd2, parameter C = {A, B}, parameter L = 8)(input [7:0] d, output [15:0] o); generate if (L == 0) assign o = C ^ d; else begin c #(.A(A + B), .B(A ^ B), .L(L-1)) u(d, o); end endgenerate endmodule
module t(input clk, input [7:0] d, output logic [31:0] o);
wire [15:0] w; c u(d, w); assign o = w; endmodule