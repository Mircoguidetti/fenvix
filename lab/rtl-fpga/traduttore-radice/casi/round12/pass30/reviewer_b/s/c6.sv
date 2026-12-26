// t - clk=2
module t(input clk, input [1:0] s, input [7:0] d, output reg [7:0] a,b,c); always @* begin {a,b,c}=0; case(s) 0:a=d; 1:b=d; 2:c=d; 3:{a,b,c}={3{d}}; endcase if(a==b) c=c^8'h1; end endmodule
