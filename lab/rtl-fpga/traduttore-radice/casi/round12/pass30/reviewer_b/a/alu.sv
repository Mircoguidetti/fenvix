// t - clk=2
module t(input clk, input [3:0] op, input [31:0] a, b, output reg [31:0] y, output reg z, c, v, n);
 reg [32:0] r; wire signed [31:0] sa=a, sb=b; reg [63:0] m;
 always @* begin r=33'd0; m=64'd0; case(op) 0:r=a+b; 1:r={1'b0,a}-{1'b0,b}; 2:r=a&b; 3:r=a|b; 4:r=a^b; 5:r=a<<b[4:0]; 6:r=a>>b[4:0]; 7:r=sa>>>b[4:0]; 8:r=sa<sb; 9:r=a<b; 10:begin m=sa*sb; r=m[63:32]; end 11: begin m={{32{a[31]}},a}*{32'b0,b}; r=m[63:32]; end 12:r={1'b0,{a[7:0],a[15:8],a[23:16],a[31:24]}}; 13:r=$signed(a[15:0])*$signed(b[15:0]); 14: r = b==0 ? 33'h1ffffffff : a/b; default: r = b==0 ? a : sa%sb; endcase end
 always @(posedge clk) begin y<=r[31:0]; c<=r[32]; z<=~|r[31:0]; n<=r[31]; v<= op==0 ? (a[31]==b[31])&&(r[31]!=a[31]) : op==1 ? (a[31]!=b[31])&&(r[31]!=a[31]) : 1'b0; end
endmodule
