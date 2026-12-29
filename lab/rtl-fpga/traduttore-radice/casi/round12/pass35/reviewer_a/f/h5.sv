module t(input a, input [3:0] b, input [3:0] c, output reg [3:0] y); 
reg [3:0] v; task f(input x); y = {4{x}} ^ c; endtask
always @* f(a); endmodule
