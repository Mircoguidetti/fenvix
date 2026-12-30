module a3(input clk, input [31:0] a, output logic [7:0] q);
 wire [31:0] w = a & ~a; always @(w) q = 8'd5;
endmodule
