module c2(input clk, input en, input [3:0] a, input [1:0] c, output reg [3:0] y, output [3:0] z);  assign z=a; real r; always @* r = a;  always @* if (en) y = a; endmodule
