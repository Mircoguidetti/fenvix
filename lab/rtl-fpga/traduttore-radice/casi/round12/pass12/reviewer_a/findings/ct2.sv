module ct2(input clk, input [3:0] a, output logic [3:0] y);
 logic [3:0] r = 1; wire c0 = r == 5; wire c1 = ~c0; always @(posedge c1) y <= y + 1;
endmodule
