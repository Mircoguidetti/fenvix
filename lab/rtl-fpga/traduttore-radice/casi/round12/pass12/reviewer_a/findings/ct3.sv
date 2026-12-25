module ct3(input clk, input [3:0] a, output logic [3:0] y);
 wire c0 = 0; wire c1 = ~c0; always @(posedge c1) y <= y + 1;
endmodule
