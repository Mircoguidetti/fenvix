module cs3(input clk, input [3:0] a, output logic [3:0] y);
 logic [3:0] r = 1; wire c1 = ~(r < r); always @(posedge c1) y <= y + 1;
endmodule
