module esc(input \clk.i , input [3:0] \6A_A , input [3:0] \d[0] , output reg [3:0] \q+1 , output [3:0] \__y ); always @(posedge \clk.i ) \q+1 <= \6A_A ^ \d[0] ; assign \__y = \q+1 + 1; endmodule
