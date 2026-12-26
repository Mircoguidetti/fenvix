// t - clk=2
module t(input clk, input [1:0] m, input [7:0] a, b, input en, output reg [7:0] q); reg ce; always @(*) case(m) 0: ce=en; 1: ce=a[0]; 2: ce=b[0]; 3: ce=0; endcase reg l; always @(clk or ce) if(!clk) l=ce; wire g=clk&l; always @(posedge g) q<=q+a; endmodule
