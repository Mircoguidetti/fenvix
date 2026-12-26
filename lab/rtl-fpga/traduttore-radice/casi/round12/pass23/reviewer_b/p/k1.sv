package p; typedef struct packed {logic [3:0] a; logic [1:0][3:0] b;} s_t; typedef enum logic [1:0] {E0,E1=2} e_t; typedef struct packed {s_t s; e_t e; int n;} c_t; localparam c_t D='{s:'{a:4'd5,b:'{4'd1,4'd2}},e:E1,n:12}; function automatic c_t up(c_t c, int n); up=c; up.n=n; endfunction endpackage
module m #(parameter p::c_t C=p::D, localparam int N=C.n*2, parameter type T=logic [C.s.a-1:0])(input [7:0] a, output [31:0] o); T t; assign t=T'(a); assign o=32'(t)+N+C.s.b[1]+C.e; endmodule
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
wire [31:0] o1,o2,o3; m u(a,o1); m #(.C(p::up(p::D,3))) v(a,o2); m #(.C('{s:'{a:3,b:'0},e:p::E0,n:p::D.n+1})) x(a,o3); assign y={o1[15:0],o2[15:0],o3[15:0]}; assign r={16'(a[4:0]+24+1+2),16'(a[4:0]+6+1+2),16'(a[2:0]+26)};

endmodule
