// wire part reads variable part of register at variable index, write at variable index in clocked (rows), border last
module g5(input clk, input [1:0] w, r, input [7:0] d, input we, output [7:0] q, output [7:0] e);
 logic [7:0] h [0:1][0:3]; always_ff @(posedge clk) if (we) h[1][w]<=d+h[0][w]; always_comb for (int i=0;i<4;i++) h[0][i]=h[1][3-i]^8'(i); assign q=h[we][r]; assign e=h[0][w];
endmodule
