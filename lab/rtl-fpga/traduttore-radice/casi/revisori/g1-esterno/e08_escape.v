`define ESC(n) \n 
module q(input clk, input we, input [3:0] a, output reg [3:0] o);
  reg [3:0] \a+b ; reg [3:0] \a//b ; reg [3:0] \c/*d ;
  always @(posedge clk) begin if (we) \a+b <= 4'd6; if (we) \a//b <= 4'd3; \c/*d <= a; o <= \a+b ^ \a//b ^ \c/*d ; end
endmodule
