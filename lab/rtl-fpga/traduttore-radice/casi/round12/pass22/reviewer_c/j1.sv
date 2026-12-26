module cz #(parameter [3:0] P=4'b1???)(input [3:0] a, output logic [7:0] y); always_comb casez (a) P: y=1; default: y=0; endcase endmodule
module t1(input clk, input [3:0] a, output [7:0] y, e); cz #(.P(4'b?1??)) u(a,y); assign e=a[2]; endmodule
module t2(input clk, input [3:0] a, output logic [7:0] y, e); always_comb case (a) 4'b1xx1: y=1; 4'b0000: y=2; default: y=3; endcase assign e=a==0?2:3; endmodule
module t3(input clk, input [3:0] a, output logic [7:0] y, e); always_comb case (a) 4'b1??1: y=1; 4'b0000: y=2; default: y=3; endcase assign e=a==0?2:3; endmodule
module t4(input clk, input [3:0] a, output logic [7:0] y, e); assign y = a === 4'b1xx1; assign e=0; endmodule
module t5(input clk, input [3:0] a, output logic [7:0] y, e); assign y = a !== 4'bxxxx; assign e=1; endmodule
module t6(input clk, input [3:0] a, output logic [7:0] y, e); assign y = a ==? 4'b1??0; assign e=a[3]&!a[0]; endmodule
module t7(input clk, input [3:0] a, output logic [7:0] y, e); localparam [3:0] K=4'b1xx0; assign y = a ==? K; assign e=a[3]&!a[0]; endmodule
module t8(input clk, input [3:0] a, output logic [7:0] y, e); localparam [3:0] K [2]='{4'b1xx0,4'b01??}; always_comb begin y=0; for (int i=0;i<2;i++) if (a ==? K[i]) y[i]=1; end assign e={a[3:2]==1,a[3]&!a[0]}; endmodule
module t9(input clk, input [3:0] a, output logic [7:0] y, e); logic [3:0] p; assign p=4'b1xx0; assign y = a ==? p; assign e=a[3]&!a[0]; endmodule
module t10(input clk, input [3:0] a, output logic [7:0] y, e); typedef enum logic [3:0] {AA=4'b1???,BB=4'b01??} o; always_comb casez (a) AA: y=1; BB: y=2; default: y=0; endcase assign e=a[3]?1:a[2]?2:0; endmodule
module t11(input clk, input [3:0] a, output logic [7:0] y, e); typedef enum logic [3:0] {AA=4'b1???,BB=4'b01??} o; always_comb case (a) AA: y=1; BB: y=2; default: y=0; endcase assign e=0; endmodule
module t12(input clk, input [3:0] a, output logic [7:0] y, e); localparam [3:0] K=4'b1???; always_comb case (a) K: y=1; default: y=0; endcase assign e=0; endmodule
module t13(input clk, input [3:0] a, output logic [7:0] y, e); localparam [3:0] K=4'b1???; always_comb if (a==K) y=1; else y=0; assign e=0; endmodule
module t14(input clk, input [3:0] a, output logic [7:0] y, e); always_comb casex (a) 4'b1xz?: y=1; default: y=0; endcase assign e=a[3]; endmodule
module t15(input clk, input [3:0] a, output logic [7:0] y, e); typedef struct packed {logic [3:0] m; logic v;} r; localparam r T [2]='{'{4'b1???,1'b1},'{4'b0?1?,1'b0}}; always_comb begin y=0; for (int i=0;i<2;i++) if (a ==? T[i].m) y=i+1; end assign e=a[3]?1:a[1]?2:0; endmodule
module t16(input clk, input [3:0] a, output logic [7:0] y, e); always_comb y = a inside {4'b1??0, 4'b0x11}; assign e=(a[3]&!a[0])|(!a[3]&a[1]&a[0]); endmodule
module t17(input clk, input [3:0] a, output logic [7:0] y, e); localparam [3:0] K=4'b1xx0; always_comb y = a inside {K}; assign e=(a[3]&!a[0]); endmodule
module t18(input clk, input [3:0] a, output logic [7:0] y, e); localparam [3:0] K=4'b1xx0; always_comb case (a) inside K: y=1; default y=0; endcase assign e=(a[3]&!a[0]); endmodule
module t19(input clk, input [3:0] a, output logic [7:0] y, e); function automatic logic m(input [3:0] v, input [3:0] p); casez (v) p: return 1; default: return 0; endcase endfunction assign y=m(a,4'b1???); assign e=a[3]; endmodule
module t20(input clk, input [3:0] a, output logic [7:0] y, e); function automatic logic m(input [3:0] v, input [3:0] p); return v ==? p; endfunction assign y=m(a,4'b1???); assign e=a[3]; endmodule
module t21(input clk, input [3:0] a, output logic [7:0] y, e); localparam [3:0] K=4'b1xx0; always_comb y = (a & K) != 0; assign e=0; endmodule
module cy #(parameter [3:0] P=4'b1???)(input [3:0] a, output logic [7:0] y); if (P[3] == 1'b1) always_comb casez (a) P: y=1; default: y=0; endcase else assign y=0; endmodule
module t22(input clk, input [3:0] a, output [7:0] y, e); cy #(.P(4'b11??)) u(a,y); assign e=&a[3:2]; endmodule
