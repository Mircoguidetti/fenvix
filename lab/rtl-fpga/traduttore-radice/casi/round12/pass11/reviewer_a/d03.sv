module d03(input clk, input [7:0] a, output reg [7:0] o);
 logic [7:0] t; always_comb t = a;
 always @(posedge clk) begin automatic logic [7:0] u = a; o <= u / a; end
endmodule
