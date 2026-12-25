module ff12(input clk, input [7:0] a, output logic [7:0] y); 
 logic c2; initial c2 <= 1; always @(posedge clk) c2 <= ~c2; always @(posedge c2) y <= y + a;
endmodule
