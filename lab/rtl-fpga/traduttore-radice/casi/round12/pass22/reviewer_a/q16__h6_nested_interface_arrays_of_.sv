// h6 nested interface arrays of params
interface i_t #(parameter int W = 4)(); logic [W-1:0] d; endinterface
module c #(parameter N=2)(i_t p[N], output [15:0] o); wire [7:0] r[N]; for (genvar i=0;i<N;i++) assign r[i] = p[i].d + i; assign o = {r[0], r[N-1]}; endmodule
module t(input [15:0] a, output [15:0] g, h); i_t #(7) i[3](); for (genvar k=0;k<3;k++) assign i[k].d = a[4*k +: 7]; c #(3) u(i, g); assign h = {1'b0, a[6:0], 8'(a[14:8] + 2)}; endmodule
