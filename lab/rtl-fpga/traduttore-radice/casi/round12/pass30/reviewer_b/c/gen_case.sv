// t - clk=2
module add #(parameter K="RIPPLE", W=9)(input [W-1:0] a,b, input ci, output [W-1:0] s, output co);
 generate case(K) "RIPPLE": begin:g wire [W:0] c; assign c[0]=ci; genvar i; for(i=0;i<W;i=i+1) begin:fa xor x1(s[i],a[i],b[i],c[i]); assign c[i+1]=(a[i]&b[i])|(c[i]&(a[i]|b[i])); end assign co=c[W]; end
 "PREFIX": begin:g genvar l,i; localparam L=$clog2(W); wire [W-1:0] G[0:L],P[0:L]; assign G[0]=a&b, P[0]=a^b; for(l=1;l<=L;l=l+1) for(i=0;i<W;i=i+1) if(i>=(1<<(l-1))) begin assign G[l][i]=G[l-1][i]|(P[l-1][i]&G[l-1][i-(1<<(l-1))]); assign P[l][i]=P[l-1][i]&P[l-1][i-(1<<(l-1))]; end else begin assign G[l][i]=G[l-1][i]; assign P[l][i]=P[l-1][i]; end
   assign {co,s}={1'b0,P[0]}^{G[L]|(P[L]&{W{ci}}),ci}; end
 default: assign {co,s}=a+b+ci; endcase endgenerate endmodule
module t(input clk, input [8:0] a,b, input ci, output reg [2:0] eq, output [9:0] r); wire [9:0] x,y,z; add u(.a,.b,.ci,.s(x[8:0]),.co(x[9])); add #("PREFIX") v(.a(a),.b(b),.ci(ci),.s(y[8:0]),.co(y[9])); add #(.K("X")) w(a,b,ci,z[8:0],z[9]); always @(posedge clk) eq<={x==y,y==z,x==z}; assign r=y; endmodule
