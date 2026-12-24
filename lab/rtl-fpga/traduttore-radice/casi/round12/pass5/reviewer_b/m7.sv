//C clk=2
module m7(input clk, input [7:0] d, input [2:0] a, output [7:0] o);
 logic [7:0] r; int i; always @(posedge clk) begin i=0; while (i<8) begin r[i] <= r[7-i] ^ d[i]; i[3:0] = i[3:0]+1; end end assign o=r;
endmodule
