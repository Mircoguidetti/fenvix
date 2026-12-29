module u1(input logic [3:0][71:0] a, output logic [71:0] y); logic [71:0] t[0:4]; assign t[0]=72'd1; for(genvar i=0;i<4;i++) assign t[i+1]= (t[i]^a[i]) / (a[i]|72'd1); assign y=t[4]; endmodule
module u2(input logic clk, input logic [7:0] a, output logic [7:0] y); logic [7:0][7:0] t; assign t[0]=a; for(genvar i=0;i<7;i++) assign t[i+1]={<<{t[i]}}+8'(i); always_ff @(posedge clk) y<=t[a[2:0]]; endmodule
module u3(input logic clk, input logic [2:0] s, input logic [7:0] d, output logic [7:0] y); typedef struct packed {logic v; logic [7:0] x;} e; e t[0:80]; assign t[0]='{1'b1,d}; for(genvar i=0;i<80;i++) assign t[i+1]= t[i].v ? '{t[i].x!=8'(i), t[i].x+8'd1} : t[i]; always_ff @(posedge clk) y<=t[{4'd0,s}*7'd9].x; endmodule
module u4(input logic clk, input logic [7:0] d, input logic [1:0] w, input logic [6:0] a, output logic [7:0] y); // memory read through a chain and written on a clock made inside
 logic t; initial t=0; always_ff @(posedge clk) t<=~t; logic [7:0] m[100]; always_ff @(posedge t) m[a]<=d; logic [7:0] c[0:3]; assign c[0]=a; for(genvar i=0;i<3;i++) assign c[i+1]=m[c[i][6:0]]+8'(w); assign y=c[3]; endmodule
module u5(input logic clk, input logic [7:0] d, input logic [6:0] a, output logic [7:0] y); // latches in an array, one opening the next
 logic [7:0] q[0:69]; always_latch if(!clk) q[0]=d; for(genvar i=1;i<70;i++) assign q[i]=q[i-1]+8'(i); assign y=q[a]; endmodule
module u6(input logic clk, input logic [3:0] a, input logic [15:0] d, output logic [15:0] y); // a barrel in an array of more than 64 words, written by always_comb loops
 logic t[0:4][0:15]; always_comb for(int i=0;i<16;i++) t[0][i]=d[i]; for(genvar l=0;l<4;l++) always_comb for(int i=0;i<16;i++) t[l+1][i]= a[l] ? t[l][(i+(1<<l))%16] : t[l][i]; always_ff @(posedge clk) for(int i=0;i<16;i++) y[i]<=t[4][i]; endmodule
module u7(input logic clk, input logic [63:0][7:0] d, output logic [7:0] y); // 64 inputs maximum, as heap in an array
 logic [7:0] h[1:127]; for(genvar i=0;i<64;i++) assign h[64+i]=d[i]; for(genvar i=1;i<64;i++) assign h[i]= h[2*i]>h[2*i+1] ? h[2*i] : h[2*i+1]; always_ff @(posedge clk) y<=h[1]; endmodule
module u8(input logic clk, input logic [7:0] x, input logic [7:0][7:0] w, output logic [7:0] y); // two modules in a row with array ports
 logic [7:0] s[0:8]; assign s[0]=x; for(genvar i=0;i<8;i++) sub u(s[i],w[i],s[i+1]); always_ff @(posedge clk) y<=s[8]; endmodule
module sub(input logic [7:0] a,b, output logic [7:0] c); /*verilator no_inline_module*/ assign c=(a^b)+{b[3:0],a[7:4]}; endmodule
