module b3(input clk, input [3:0] a, output logic [7:0] q);
 wire [3:0] w = a & ~a; always @(w) q = 8'd5;
endmodule
