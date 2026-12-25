module xd1(input clk, input [7:0] a, b, output logic [19:0] y);
 wire [31:0] k = 32'(a > b) - 32'(b > a); wire [11:0] h = k[31:20]; assign y = {a, h};
endmodule
