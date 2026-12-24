module c1(input clk, input en, input [3:0] a, input [1:0] c, output reg [3:0] y, output [3:0] z);  assign z=a; reg [3:0] d; always @* d[1:0]=c; always @* d[2:1]=c;  always @* if (en) y = a; endmodule
