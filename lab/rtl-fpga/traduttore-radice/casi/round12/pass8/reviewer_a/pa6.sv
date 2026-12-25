module pa6(input clk, input [7:0] a, b, input [31:0] e, output logic [127:0] y); assign y = {a, 32'(-32'(a<b)), b, ~32'(a==b), e, a, b}; endmodule
