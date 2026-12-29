// parameterized type FIFO with first-word-fall-through and almost flags, dual module sizes; array of instances
module fq #(parameter type T=logic[7:0],parameter int D=4,localparam A=$clog2(D))(input clk,rst,input wr,rd,input T d,output T q,output logic e,f,af);
 T m[D]; logic [A:0] w,r; assign e=w==r; assign f=w[A]!=r[A]&&w[A-1:0]==r[A-1:0]; assign af=(A+1)'(w-r)>=(A+1)'(D-1); assign q=e?d:m[r[A-1:0]];
 always_ff @(posedge clk) if(rst) {w,r}<='0; else begin w<=w+(wr&!f); r<=r+(rd&!e); end always_ff @(posedge clk) if(wr&!f) m[w[A-1:0]]<=d; endmodule
module c7(input clk,rst,input [2:0] wr,rd,input [2:0][7:0] d,output [2:0][7:0] q,output [2:0] e,f,af,input [36:0] D,output [36:0] Q,output [2:0] E);
 fq u[2:0](.clk,.rst,.wr,.rd,.d,.q,.e,.f,.af); typedef struct packed {logic [4:0] a; logic [31:0] b;} t; fq #(t,16) b(clk,rst,wr[0],rd[1],D,Q,E[0],E[1],E[2]);
endmodule
