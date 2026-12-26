// t - clk=2
module t(input clk, input [1:0] i, input [31:0] d, output reg [7:0] b, output reg p, output reg [7:0] g); always @* begin case(i) 2'h0:b=d[7:0]; 2'h1:b=d[15:8]; 2'h2:b=d[23:16]; 2'h3:b=d[31:24]; endcase p=^b; g=b^(b>>1); if(p) g=g|8'h80; end endmodule
