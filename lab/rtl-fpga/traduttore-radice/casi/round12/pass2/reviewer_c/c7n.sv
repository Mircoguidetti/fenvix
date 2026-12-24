module c7n(input clk, input en, input [3:0] a, input [1:0] c, output reg [3:0] y, output [3:0] z);  assign z=a; string s; always @* if (en) s = "a"; else s="b";  always @* y = a; endmodule
