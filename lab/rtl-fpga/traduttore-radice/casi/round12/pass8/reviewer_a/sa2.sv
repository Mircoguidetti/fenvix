module sa2(input clk, input [7:0] a, b, input [31:0] e, output logic [43:0] y); assign y = {12'(e), {32{a<b}}} >> 11; endmodule
