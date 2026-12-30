module a1(input clk, input [15:0] a, output logic [7:0] q);
 wire [15:0] w = a & ~a; wire c = 1'b0;
 always @(w or posedge c) q = 8'd5;
endmodule
