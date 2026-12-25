typedef enum logic signed [2:0] {E0=-2,E1,E2,E3} en_t;
typedef struct packed {logic signed [3:0] s; logic [3:0] u;} st_t;
typedef union packed {st_t f; logic [7:0] b;} un_t;
module t_b1(input clk, input signed [3:0] m1 /*=-1*/, input [3:0] p9 /*9*/, input [7:0] h /*8'hA5*/, input [0:7] r /*8'hA5*/, input signed [7:0] n /*-128*/, input [99:0] w /*{4'h8,96'h1}*/, input signed [99:0] sw, input one, output [49:0][31:0] o);
 st_t s; assign s = h; un_t u; assign u.b = h;
 logic [0:3][7:0] q; assign q = 32'h01020304; logic [3:0][7:0] q2; assign q2 = 32'h01020304;
 logic [7:0] m [2:0][0:1]; always_comb for (int i=0;i<3;i++) for (int j=0;j<2;j++) m[i][j] = 8'(10*i+j) + h;
 int cnt; always_comb begin cnt = 0; foreach (m[i,j]) cnt = cnt*3 + i*2 + j; end
 int c2; always_comb begin c2 = 0; for (byte unsigned i = 250; i > 3; i++) c2++; end
 function automatic int dflt(int a, int b = a*2); return a+b; endfunction
 function automatic logic [3:0] trunc(input logic [15:0] x); trunc = x; endfunction
 en_t e; assign e = E1; wire signed [15:0] sx = s.s; wire [15:0] ux = m1; wire signed [15:0] cx = {m1};
 logic [15:0] asg; always_comb begin asg = 16'hF000; asg[7:0] += h; asg >>>= 4; end
 logic signed [15:0] asg2; always_comb begin asg2 = 16'shF000; asg2 >>>= 4; end
 logic [3:0] pp; int pi; always_comb begin pp = 15; pi = pp++; pi = pi*100 + pp; end
 assign o[0]=sx; assign o[1]=ux; assign o[2]=cx; assign o[3]=e; assign o[4]=e.next(); assign o[5]=q[0]; assign o[6]=q2[0]; assign o[7]=r[0:3]; assign o[8]=r[2 +: 3]; assign o[9]=r[4 -: 3];
 assign o[10]=cnt; assign o[11]=c2; assign o[12]=dflt(3)+dflt(1,1); assign o[13]=trunc(16'h1234+h); assign o[14]=asg; assign o[15]=asg2; assign o[16]=pi;
 assign o[17]=n/m1; assign o[18]=(-m1); assign o[19]=n>>>1; assign o[20]=(n>>>1)+8'd0; assign o[21]=n>>1; assign o[22]={n>>>1}; assign o[23]=32'(n>>>1); assign o[24]=m1*m1; assign o[25]=8'(m1)*p9; assign o[26]=$signed(p9)*m1;
 assign o[27]=sw>>>96; assign o[28]=(sw<0); assign o[29]=(w<0); assign o[30]=sw/sw; assign o[31]=(sw%7); assign o[32]=$clog2(w); assign o[33]=$countones(w); assign o[34]=(p9 + 4'd8) >> 1; assign o[35]=(p9+4'd8)>>1'b1; 
 wire [3:0] nn=(p9+4'd8)>>1; assign o[36]=nn; assign o[37]={(p9+4'd8)>>1}; assign o[38]= one ? m1 : p9; assign o[39]= m1 == p9 ? 1 : 2; assign o[40]= m1 == 4'hf; assign o[41]= m1 == -1; assign o[42] = p9 == -7; assign o[43] = &m1[3:0] + 1; assign o[44]= !p9 + 2; assign o[45] = -p9 ** 2; assign o[46] = 2 ** 3 ** 2; assign o[47] = p9[m1]; assign o[48]= h[p9 -: 2]; assign o[49]= {<<{h}};
endmodule //SIM m1=15,p9=9,h=0xa5,r=0xa5,n=0x80,w=0x8000000000000000000000001,sw=0x8000000000000000000000001,one=1 -> o
