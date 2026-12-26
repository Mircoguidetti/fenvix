module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
typedef union packed {logic [15:0] h; logic [1:0][7:0] b; struct packed {logic [3:0] a,b,c,d;} n;} u_t; u_t u;
always_comb begin u.h={a,b}; u.b[i[0]]=8'h5a; u.n.c=j; y={u.h,u.n.a}; end
always_comb begin logic [15:0] h; h={a,b}; if(i[0]) h[15:8]=8'h5a; else h[7:0]=8'h5a; h[7:4]=j; r={h,h[15:12]}; end

endmodule
