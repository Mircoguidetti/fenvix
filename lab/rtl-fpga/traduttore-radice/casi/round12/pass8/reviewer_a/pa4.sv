module pa4(input clk, input [7:0] a, b, input [31:0] e, output logic [95:0] y); assign y = {b, {32{a<b}}, 24'(a), e}; endmodule
