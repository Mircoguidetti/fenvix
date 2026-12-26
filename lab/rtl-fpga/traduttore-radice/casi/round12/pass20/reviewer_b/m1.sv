module ks #(parameter int P=0)(output [15:0] o); assign o=P; endmodule
package pz; localparam logic [3:0] N=12; localparam logic [7:0] BASE=8'hf0; typedef struct packed {logic [7:0] w; logic [7:0] d;} c_t; localparam c_t CFG='{w:200,d:100}; typedef enum logic [3:0] {E1=9,E2=10} e_t; localparam logic [7:0] T [2]='{200,100}; function automatic logic [7:0] f(int x); return x+200; endfunction endpackage
module t_m1(output [15:0] y1,e1); ks #(.P(pz::N+pz::N)) u(y1); assign e1=24; endmodule
module t_m2(output [15:0] y1,e1); import pz::*; ks #(.P(N+N)) u(y1); assign e1=24; endmodule
module t_m3(output [15:0] y1,e1); import pz::*; ks #(.P(CFG.w+CFG.d)) u(y1); assign e1=300; endmodule
module t_m4(output [15:0] y1,e1); localparam pz::c_t C='{w:200,d:100}; ks #(.P(C.w+C.d)) u(y1); assign e1=300; endmodule
module t_m5(output [15:0] y1,e1); import pz::*; ks #(.P(E1+E2)) u(y1); assign e1=19; endmodule
module t_m6(output [15:0] y1,e1); localparam logic [7:0] T [2]='{200,100}; ks #(.P(T[0]+T[1])) u(y1); assign e1=300; endmodule
module t_m7(output [15:0] y1,e1); ks #(.P(pz::BASE+8'h20)) u(y1); assign e1=16'h110; endmodule
module t_m8(output [15:0] y1,e1); ks #(.P(pz::f(1)+pz::f(2))) u(y1); assign e1=(201+202); endmodule
module t_m9(output [15:0] y1,e1); localparam logic [15:0] A=16'hC864; ks #(.P(A[15:8]+A[7:0])) u(y1); assign e1=300; endmodule
module t_ma(output [15:0] y1,e1); localparam logic [1:0][7:0] A=16'hC864; ks #(.P(A[1]+A[0])) u(y1); assign e1=300; endmodule
module t_mb(output [15:0] y1,e1,y2,e2); localparam logic [1:0][7:0] A=16'hC864; for(genvar i=0;i<2;i++) begin wire [15:0] z; ks #(.P(A[i]+8'd100)) u(z); end assign y1=genblk1[0].z; assign y2=genblk1[1].z; assign e1=200; assign e2=300; endmodule
module km #(parameter logic [7:0] ADDR=0, parameter int SZ=0)(output [15:0] o); ks #(.P(ADDR+SZ[7:0])) u(o); endmodule
module t_mc(output [15:0] y1,e1); km #(8'hf0,32) u(y1); assign e1=16'h110; endmodule
module t_md(output [15:0] y1,e1); ks #(.P({4'd9}+{4'd8})) u(y1); assign e1=17; endmodule
module t_me(output [15:0] y1,e1); typedef enum logic [3:0] {E1=9,E2=10} e_t; ks #(.P(E1+E2)) u(y1); assign e1=19; endmodule
module t_mf(output [15:0] y1,e1); localparam logic [7:0] A=200; ks #(.P(A[7:0]*2'd2)) u(y1); assign e1=400; endmodule
module t_mg(output [15:0] y1,e1); localparam X=8'd200; ks #(.P(X+X)) u(y1); assign e1=400; endmodule
module t_mh(output [15:0] y1,e1); localparam logic [3:0] X=12; localparam int K=X+X; ks #(K) u(y1); assign e1=24; endmodule
