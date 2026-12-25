module ff11(input clk, input [7:0] a, output logic [7:0] y); 
 logic c2; initial c2 <= 0; always @(posedge clk) c2 <= ~c2; always @(negedge c2) y <= y + a;
endmodule
