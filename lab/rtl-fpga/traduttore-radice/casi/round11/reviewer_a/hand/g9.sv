//// fi1 
module fi1(input clk, input [1:0] a, output reg [7:0] q); localparam logic [7:0] T [4] = '{1,2,7,9}; reg [7:0] m [0:3]; function automatic [7:0] f(input [7:0] x); logic [7:0] t; t = x * 3; return t ^ 1; endfunction integer i; initial for (i=0;i<4;i=i+1) if (T[i] > 3) m[i] = f(i); else m[i] = 8'h55; always @(posedge clk) q <= m[a]; endmodule
//// fi2 
module fi2(input clk, input [1:0] a, output reg [7:0] q); reg [7:0] m [0:3]; reg [7:0] s = 5; function automatic [7:0] f(input [7:0] x); logic [7:0] t; t = x * 3; return t ^ 1; endfunction integer i; initial for (i=0;i<4;i=i+1) if (s[i]) m[i] = f(i); else m[i] = 8'h55; always @(posedge clk) begin q <= m[a]; s <= s + 1; end endmodule
