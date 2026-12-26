// t - clk=2
module t(input clk, input [1:0] st, input [3:0] i, output reg [1:0] n, output reg [3:0] o); parameter A=0,B=1,C=2,D=3; always @(st or i) begin case(st) A: if(i[0]) n=B; else n=A; B: if(i[1]) n=C; else n=B; C: n=D; D: n=i[3]?A:D; endcase end always @(st or n) begin o=0; case(st) A:o[0]=n!=A; B:o[1]=1; C:o[2]=1; D:o[3]=n==A; endcase end endmodule
