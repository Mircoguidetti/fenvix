module t1(input clk, input rst_n, input [7:0] a, output logic [7:0] y, output logic [7:0] e); always @(posedge clk or negedge rst_n) if (!rst_n) y<=8'h5; else if (a[0]) y<=a; always @(posedge clk or negedge rst_n) e <= !rst_n ? 5 : a[0] ? a : e; endmodule
module t2(input clk, input [7:0] a, output logic [7:0] y, e); always @(a[3:0]) y=a[3:0]+a[7:4]; assign e=y; endmodule
module t3(input clk, input [7:0] a, output logic [7:0] y); logic [7:0] g; always_ff @(posedge clk) g<=a; function [7:0] f(input x); f = x ? g : 0; endfunction always @(posedge clk) y<=f(a[0]); endmodule
module t4(input clk, input [7:0] a, output logic [7:0] y); wire [7:0] w; assign w = f(a); function [7:0] f(input [7:0] x); f = x + g; endfunction logic [7:0] g; always_ff @(posedge clk) g<=a; assign y=w; endmodule
module t5(input clk, input [7:0] a, output logic [7:0] y); logic [7:0] m[4]; always_ff @(posedge clk) begin m[a[1:0]] <= a; y <= m[a[3:2]]; end endmodule
module t6(input clk, input [7:0] a, output logic [7:0] y); logic en; always_latch if (!clk) en = a[0]; wire g = clk & en; always_ff @(posedge g) y<=a; endmodule
module t7(input clk, input [7:0] a, output logic [7:0] y); logic d; always_ff @(posedge clk) d<=~d; always_ff @(posedge d) y<=a; endmodule
module t8(input clk, input [7:0] a, output logic [7:0] y); integer i; always @(posedge clk) begin for (i=0;i<8;i=i+1) if (a[i]) y<=i; end endmodule
module t9(input clk, input [7:0] a, output logic [7:0] y); integer i; always @(posedge clk) for (i=0;i<4;i=i+1) if (a[i]) y[i]<=1; wire [2:0] z=i; endmodule
module t10(input clk, input [7:0] a, output logic [7:0] y, output [3:0] y2); integer i; always @(posedge clk) begin : b for (i=0;i<8;i=i+1) if (a[i]) disable b; end assign y2=i; assign y=0; endmodule
module t11(input clk, input [7:0] a, output logic [7:0] y); logic [7:0] q; always @(posedge clk) begin q = a; y <= q; q = q + 1; end endmodule
module t12(input clk, input [7:0] a, output logic [7:0] y); always @* begin y = a; if (a[0]) y[a[2:0]] = 0; end endmodule
module t13(input clk, input [7:0] a, output wire [7:0] y); wire [7:0] b = a[0] ? 8'bz : a; assign y = b; endmodule
module t14(input clk, input [7:0] a, output wire [7:0] y); assign y[3:0] = a[0] ? a[3:0] : 4'bz; assign y[3:0] = a[0] ? 4'bz : a[7:4]; assign y[7:4]=0; endmodule
module t15(input clk, input [7:0] a, output logic [7:0] y); always @(posedge clk) begin if (a==0) y <= 0; y <= y + 1; if (a[1]) y[3:0] <= 7; end endmodule
module t16(input clk, input [7:0] a, output logic [7:0] y); always_ff @(posedge clk) y <= {<<{a}}; endmodule
module t17(input clk, input [7:0] a, output logic [7:0] y); always_comb {<<2{y}} = a; endmodule
module t18(input clk, input [7:0] a, output logic [7:0] y); assign y = {<<3{a}}; endmodule
module t19(input clk, input [7:0] a, output logic [7:0] y); always_comb {<<3{y}} = a; endmodule
module t20(input clk, input [7:0] a, output logic [7:0] y); assign y = {<<4{a[4:0], a[7:5]}}; endmodule
module t21(input clk, input [7:0] a, output logic [7:0] y); logic [3:0] p; logic [3:0] q; always_comb {>>{p,q}} = {<<4{a}}; assign y={q,p}; endmodule
module t22(input clk, input [7:0] a, output logic [7:0] y); always @(negedge clk) y <= a; endmodule
module t23(input clk, input [7:0] a, output logic [7:0] y); initial y = 8'h33; always @(posedge clk) y <= y ^ a; endmodule
module t24(input clk, input [7:0] a, output logic [7:0] y); logic [7:0] m [0:3]; integer k; initial for (k=0;k<4;k=k+1) m[k]=k*17; always @(posedge clk) y <= m[a[1:0]]; endmodule
module t25(input clk, input [7:0] a, output logic [7:0] y); logic [7:0] n; always_comb begin n = y; case (a[1:0]) 0: n = y+1; 1: n = y-1; endcase end always_ff @(posedge clk) y<=n; endmodule
module t26(input clk, input [7:0] a, output logic [7:0] y); wire [7:0] s, c; genvar i; generate for (i=0;i<8;i=i+1) if (i==0) begin assign s[i]=a[i]; assign c[i]=a[i]; end else begin assign s[i]=a[i]^c[i-1]; assign c[i]=a[i]&c[i-1]; end endgenerate assign y=s; endmodule
module t27(input clk, input [7:0] a, output logic [7:0] y); real r; always_comb begin y = a; end endmodule
module t28(input clk, input [7:0] a, output logic [7:0] y); always_ff @(posedge clk) begin automatic logic [7:0] t = a; t = t + y; y <= t; end endmodule
module t29(input clk, input [7:0] a, output logic [7:0] y); always_ff @(posedge clk) begin int c = 0; c = c + 1; y <= c; end endmodule
module t30(input clk, input [7:0] a, output logic [7:0] y); always_ff @(posedge clk) begin static int c = 0; c = c + 1; y <= c; end endmodule
