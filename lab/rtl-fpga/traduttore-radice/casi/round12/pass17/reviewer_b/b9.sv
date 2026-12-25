module c160arreq(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output logic [63:0] y, output [63:0] e);
 logic [7:0] m[2],n[2],o[1:0],p[2]; assign m='{a,b}; assign n='{b,a}; assign o='{a,b}; assign p = s[0]?m:n; assign y={m==n, m!=n, p[0],p[1], o==m}; assign e={a==b,a!=b,s[0]?{a,b}:{b,a},1'b1}; endmodule
module c161arrport(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output logic [63:0] y, output [63:0] e);
 logic [7:0] m[0:3]; logic [7:0] o[3:0]; assign m='{w[7:0],w[15:8],w[23:16],w[31:24]}; d161 u(.x(m),.z(o)); assign y={o[3],o[2],o[1],o[0]}; assign e=w; endmodule
module d161(input [7:0] x[3:0], output logic [7:0] z[4]); always_comb for (int i=0;i<4;i++) z[i]=x[i]+0; endmodule
module c162slice(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output logic [63:0] y, output [63:0] e);
 logic [7:0] m[0:3],n[0:3]; assign m='{w[7:0],w[15:8],w[23:16],w[31:24]}; always_comb begin n=m; n[1:2]=m[2:3]; n[3]=a; end assign y={n[0],n[1],n[2],n[3]}; assign e={w[7:0],w[23:16],w[31:24],a}; endmodule
module c163patt(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output logic [63:0] y, output [63:0] e);
 typedef struct packed {logic [3:0] x; logic [7:0] z; logic [1:0] k;} t; t q,r,u; logic [3:0][3:0] v; logic [7:0] m[4]; assign q='{z:a,default:'1}; assign r='{x:s,z:b,k:2'd2}; assign u='{4'd3,b,2'd1}; assign v='{2:s,default:4'd6}; assign m='{4{a}}; logic [1:0][3:0] z; assign z='{s,4'h9};
 assign y={q,r,v,m[3],z}; assign e={4'hf,a,2'b11,s,b,2'd2,4'd6,s,4'd6,4'd6,a,s,4'h9}; endmodule
module c164mdarr(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output logic [63:0] y, output [63:0] e);
 logic [7:0] m[2][3]; initial for (int i=0;i<2;i++) for(int j=0;j<3;j++) m[i][j]=0; always_ff @(posedge clk) if (s[2:1]!=3) m[s[0]][s[2:1]]<=a; logic [47:0] f=0; always @(posedge clk) if (s[2:1]!=3) f[8*(s[0]*3+s[2:1]) +: 8]<=a; assign y={m[1][2],m[1][1],m[1][0],m[0][2],m[0][1],m[0][0]}; assign e=f; endmodule
module c165lit(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output logic [63:0] y, output [63:0] e);
 localparam logic [7:0] T[4]='{8'd1,8'd20,8'd33,8'd77}; localparam int U[2][2]='{'{1,2},'{3,4}}; function automatic logic [7:0] g(int i); return T[i]*2; endfunction assign y={T[s[1:0]],8'(U[s[0]][s[1]]),g(s[3:2])}; wire [7:0] p=s[1]?(s[0]?77:33):(s[0]?20:1); wire [7:0] q=s[3]?(s[2]?154:66):(s[2]?40:2); assign e={p,8'(1+2*s[0]+s[1]),q}; endmodule
module c166whole(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output logic [63:0] y, output [63:0] e);
 logic [7:0] m[4]='{default:0}, n[4]='{default:0}; always_ff @(posedge clk) begin if (s[0]) m<='{default:8'h11}; else begin m<=n; m[s[2:1]]<=a; end n<='{a,b,m[0],m[1]}; end logic [31:0] f=0,g=0; always @(posedge clk) begin if (s[0]) f<=32'h11111111; else begin f<=g; f[8*s[2:1] +: 8]<=a; end g<={f[15:8],f[7:0],b,a}; end assign y={m[3],m[2],m[1],m[0]}; assign e=f; endmodule
module c167packarr(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output logic [63:0] y, output [63:0] e);
 logic [7:0] m[4]; assign {>>{m}}=w; logic [31:0] z; assign z={m[3],m[2],m[1],m[0]}; assign y=z; assign e={w[7:0],w[15:8],w[23:16],w[31:24]}; endmodule
module c168instarr(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output logic [63:0] y, output [63:0] e);
 logic [7:0] m[4],n[4]; assign m='{a,b,a^b,a&b}; d168 u[3:0](.clk(clk),.x(m),.k(s),.z(n)); assign y={n[0],n[1],n[2],n[3]}; wire [7:0] k0=a+s[3],k1=b+s[2],k2=(a^b)+s[1],k3=(a&b)+s[0]; assign e={k0,k1,k2,k3}; endmodule
module d168(input clk, input [7:0] x, input k, output [7:0] z); assign z=x+k; endmodule
module c169arred(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output logic [63:0] y, output [63:0] e);
 logic [7:0] m[4]; assign m='{w[7:0],w[15:8],w[23:16],w[31:24]}; assign y={8'(m.sum()),m.or(),m.and(),m.xor()}; assign e={8'(w[7:0]+w[15:8]+w[23:16]+w[31:24]),w[7:0]|w[15:8]|w[23:16]|w[31:24],w[7:0]&w[15:8]&w[23:16]&w[31:24],w[7:0]^w[15:8]^w[23:16]^w[31:24]}; endmodule
module c170past(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output logic [63:0] y, output [63:0] e);
 logic [7:0] q=0,r=0,p=0; always_ff @(posedge clk) begin q<=$past(a); p<=a; r<=p; end assign y=q; assign e=r; endmodule
module c171fcase(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output logic [63:0] y, output [63:0] e);
 logic [7:0] q; (* full_case, parallel_case *) always_comb begin q=8'h7; case (s) // synopsys full_case
  0: q=a; 1,2: q=b; endcase end assign y=q; assign e=s==0?a:s==1||s==2?b:7; endmodule
