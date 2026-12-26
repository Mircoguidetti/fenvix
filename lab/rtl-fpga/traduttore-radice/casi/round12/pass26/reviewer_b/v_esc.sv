//C \clk.a =2
module esc(input \clk.a , input [3:0] \a[0] , input a, output reg [3:0] \q$1 , output reg [3:0] \q<1> , output reg class_, output [3:0] \wire ); wire [3:0] \in/x ; reg [1:0] \reg ; assign \in/x = \a[0] + a; always @(posedge \clk.a ) begin \q$1 <= \in/x ; \q<1> <= \q$1 ^ {2{\reg }}; \reg <= \reg + 1; class_ <= \reg [0]; end assign \wire = \in/x ; endmodule
