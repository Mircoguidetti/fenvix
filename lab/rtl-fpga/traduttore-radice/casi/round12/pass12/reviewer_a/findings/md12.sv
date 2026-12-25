module md12(input clk, input [7:0] a, b, output logic [7:0] y);
 logic [7:0] w; always_comb w = 0; always_comb w = a & b;
 always_ff @(posedge clk) y <= y + w;
endmodule
