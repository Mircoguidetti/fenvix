module c1(input logic clk, input logic signed [7:0] a, output logic signed [7:0] y [0:7]);
 localparam logic signed [7:0] P [1:4] = '{-1, 2, 3, -4}; localparam logic signed [7:0] Q [4:1] = '{-1, 2, 3, -4}; localparam int R [2] = '{0, 5};
 assign y[0]=a / P[1]; assign y[1]=a / P[4]; assign y[2]=a / Q[4]; assign y[3]=a / Q[1]; assign y[4]=a % Q[4]; assign y[5]=a / P[2]; assign y[6]=8'(a / R[1]); assign y[7]=a % P[1]; endmodule
module c2(input logic clk, input logic [31:0] a, output logic [7:0] y [0:3]);
 localparam int L [1:3] = '{-2, 4, 30}; logic [31:1] v; assign v=a[31:1]; for (genvar i=1;i<4;i++) if (i>1) assign y[i]=8'(v[L[i] -: 2]); else assign y[i]=v[(L[i]+3) +: 8]; assign y[0]=0; endmodule
module c3(input logic clk, input logic signed [7:0] a, output logic signed [7:0] y [0:3]);
 localparam logic signed [7:0] P [1:2][0:1] = '{'{-1, 2}, '{3, -4}}; assign y[0]=a / P[1][0]; assign y[1]=a / P[1][1]; assign y[2]=a/P[2][0]; assign y[3]=a%P[1][0]; endmodule
module c4(input logic clk, input logic signed [7:0] a, output logic signed [7:0] y [0:3]);
 typedef struct packed {logic signed [7:0] k; logic [3:0] s;} cf; localparam cf P [1:2] = '{'{-1, 2}, '{3, 4}}; assign y[0]=a / P[1].k; assign y[1]=a >>> P[1].s; assign y[2]=a/P[2].k; assign y[3]=a%P[1].k; endmodule
module c5(input logic clk, input logic signed [7:0] a, output logic signed [7:0] y [0:3]);
 function automatic logic signed [7:0] f(input logic signed [7:0] x, input int i); logic signed [7:0] k = i==0 ? -1 : 3; logic signed [7:0] m; m = k; return x / m; endfunction assign y[0]=f(a,0); assign y[1]=f(a,1); assign y[2]=0; assign y[3]=0; endmodule
module c6(input logic clk, input logic [7:0] a, b, output logic [7:0] y [0:3]);
 function automatic logic [7:0] f(input logic [7:0] x, z); logic [7:0] k = z | 1; return x / k; endfunction function automatic logic [7:0] g(input logic [7:0] x, z); logic [7:0] k = z & 0; return x / k; endfunction assign y[0]=f(a,b); assign y[1]=g(a,b); assign y[2]=0; assign y[3]=0; endmodule
