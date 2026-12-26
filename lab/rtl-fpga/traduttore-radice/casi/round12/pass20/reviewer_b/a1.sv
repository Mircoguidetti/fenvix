// contexts: self-determined places
module t_a1(input [3:0] a,b, input [7:0] c, output y1,e1,y2,e2,y3,e3,y4,e4,y5,e5,output [7:0] y6,e6,output [7:0] y7,e7);
 wire [3:0] s=a+b; wire [4:0] s5={1'b0,a}+{1'b0,b};
 assign y1=!(a+b); assign e1=(s==0);
 assign y2=(a+b)&&c[0]; assign e2=(s!=0)&c[0];
 assign y3=(a+b)?c[1]:c[2]; assign e3=(s!=0)?c[1]:c[2];
 assign y4=&(a+b); assign e4=(s==4'hf);
 assign y5=^(a+b); assign e5=s[0]^s[1]^s[2]^s[3];
 assign y6=c>>(a+b); assign e6=(s>7)?0:c>>s;
 assign y7={a+b,a-b}; wire [3:0] d=a-b; assign e7={s,d};
endmodule
module t_a2(input [3:0] a,b, input [15:0] c, output y1,e1,output [7:0] y2,e2,y3,e3,y4,e4,y5,e5,output [7:0] y6,e6,y7,e7);
 wire [3:0] s=a+b; wire [4:0] s5={1'b0,a}+{1'b0,b};
 assign y1=c[a+b]; assign e1=c[s];
 assign y2=$countones(a+b); assign e2=s[0]+s[1]+s[2]+s[3];
 assign y3=$signed(a+b); assign e3={{4{s[3]}},s};
 assign y4=$unsigned(a+b); assign e4={4'b0,s};
 assign y5=8'(a+b); assign e5={4'b0,s};
 assign y6=$clog2(a+b); assign e6= s<=1?0:s<=2?1:s<=4?2:s<=8?3:4;
 assign y7=unsigned'(a+b); assign e7={4'b0,s};
endmodule
module kid(input [7:0] p, output [7:0] q); assign q=p; endmodule
module t_a3(input [3:0] a,b, input signed [3:0] sa, output [7:0] y1,e1,y2,e2,y3,e3,y4,e4,y5,e5,output [7:0] y6,e6);
 wire [4:0] s5={1'b0,a}+{1'b0,b};
 function automatic [7:0] f(input [7:0] x); return x; endfunction
 function automatic [7:0] g(input [3:0] x,z); return x+z; endfunction
 function automatic [7:0] h(input [3:0] x,z); h=x+z; endfunction
 kid k(a+b,y1); assign e1=s5;
 assign y2=f(a+b); assign e2=s5;
 assign y3=g(a,b); assign e3=s5; assign y4=h(a,b); assign e4=s5;
 kid k2(sa,y5); assign e5={{4{sa[3]}},sa};
 assign y6=f(sa); assign e6={{4{sa[3]}},sa};
endmodule
module t_a4(input [3:0] a,b, input signed [3:0] sa, output reg [3:0] y1,e1,y2,e2,y3,e3);
 wire [4:0] s5={1'b0,a}+{1'b0,b};
 always_comb begin case(a+b) 5'd16: y1=1; 5'd17: y1=2; 4'd1: y1=3; default: y1=0; endcase e1= s5==16?1:s5==17?2:s5==1?3:0;
  case(sa) -1: y2=1; 4'sd3:y2=2; 5: y2=3; -8: y2=4; default:y2=0; endcase e2= sa==4'hf?1:sa==3?2:sa==5?3:sa==4'h8?4:0;
  case(sa) 5'd15: y3=1; 4'd14: y3=2; default: y3=0; endcase e3= sa==4'hf?1:sa==4'he?2:0; end
endmodule
module kids(input signed [3:0] p, output signed [3:0] q); assign q=p; endmodule
module t_a5(input signed [3:0] a, output [7:0] y1,e1,output signed [7:0] y2,e2);
 kids k1(a,y1); kids k2(a,y2); assign e1={{4{a[3]}},a}; assign e2=e1;
endmodule
module t_a7(input clk, input [3:0] a, input signed [7:0] s, output logic [7:0] y1,e1,output logic signed [7:0] y2,e2,y3,e3,y4,e4);
 always_comb begin y1=8'hf0; y1>>=a[1:0]; y1+=a; e1=(8'hf0>>a[1:0])+a; y2=s; y2>>>=a[1:0]; e2=s>>>a[1:0]; y3=s; y3/=2; e3=(s+(s[7]?1:0))>>>1; y4=s; y4%=4'sd3; e4= s%3; end
endmodule
module arr(input logic [7:0] i [0:3], output logic [7:0] o [3:0]); assign o=i; endmodule
module t_a9(input [7:0] a,b,c,d, output [31:0] y1,e1,y2,e2,y3,e3);
 logic [7:0] x [3:0]; logic [7:0] z [0:3]; logic [7:0] w[4]; assign x[3]=a; assign x[2]=b; assign x[1]=c; assign x[0]=d;
 arr u(x,z); assign y1={z[0],z[1],z[2],z[3]}; assign e1={a,b,c,d};
 logic [7:0] t[0:3]; assign t=x; assign y2={t[0],t[1],t[2],t[3]}; assign e2={a,b,c,d};
 always_comb begin w[0:1]=x[3:2]; w[2:3]=x[1:0]; end assign y3={w[0],w[1],w[2],w[3]}; assign e3={a,b,c,d};
endmodule
module bitk(input a, input [1:0] b, output c); assign c=a^b[0]&b[1]; endmodule
module t_a10(input [3:0] a, input [7:0] b, output [3:0] y1,e1,output [0:3] y2,e2, output [3:0] y3,e3);
 bitk u[3:0](a,b,y1); bitk w[0:3](a,b,y2); genvar i;
 for(i=0;i<4;i++) begin assign e1[i]=a[i]^b[2*i]&b[2*i+1]; assign e2[i]=a[3-i]^b[2*(3-i)]&b[2*(3-i)+1]; end
 bitk z[5:2](.a(a),.b(b),.c(y3)); assign e3=e1;
endmodule
module t_a11(input [7:0] a, output logic [3:0] y1,e1,y2,e2); logic [7:0] m; logic r[7:0]; assign m=a; always_comb begin y1=15; e1=0; foreach(m[i]) if(m[i]) y1=i; e1= a[0]?0:a[1]?1:a[2]?2:a[3]?3:a[4]?4:a[5]?5:a[6]?6:a[7]?7:15;
 for(int i=0;i<8;i++) r[i]=a[i]; y2=15; foreach(r[i]) if(r[i]) y2=i; e2=e1; end
endmodule
module t_a12(input [3:0] a,b, input signed [3:0] s, input [7:0] c, output [7:0] y1,e1,y2,e2,y3,e3, output y4,e4,y5,e5,y6,e6);
 assign y1=(a+b)>>1; assign e1=({1'b0,a}+{1'b0,b})>>1; assign y2=(a+b)/2; assign e2=e1; assign y3= s+a; assign e3={4'b0,s}+a; 
 assign y4= ~a==8'hf5; assign e4=(a==4'ha); assign y5= -a==8'hff; assign e5=(a==1); assign y6= (a-b)<0; assign e6=0;
endmodule
