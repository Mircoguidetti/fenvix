module gl(input clk, input en, input [5:0] d, output reg [5:0] a);
 reg e2=0; always @(negedge clk) e2 <= en; wire g = ~clk & e2;
 always @(posedge g) a <= d;
endmodule
