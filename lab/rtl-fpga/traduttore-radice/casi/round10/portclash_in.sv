module portclash_in(input clk, input [7:0] i [0:1], input [7:0] \i[0] , output reg [7:0] o);
 always @(posedge clk) o <= i[0] - \i[0] ;
endmodule
