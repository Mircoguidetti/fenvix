//C clk=2 
module l6(input clk,input [3:0] a,b,output reg [3:0] y); localparam P=1; wire [1:0] w={1'b0,a[0]&1'b0}; always @(w) y=a+w; endmodule
