module e4(input clk, input [7:0] a, b, output logic [7:0] y);
 always_ff @(posedge clk) y <= (a / a) & b;
endmodule
