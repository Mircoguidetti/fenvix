package p; typedef union packed { logic [63:0] w; logic [7:0][7:0] b; logic [3:0][15:0] h; } u_t; endpackage
module t import p::*; (input logic clk, input logic [7:0] be, input logic [3:0] a, input u_t d, input logic h, output u_t q); u_t m [16]; always_ff @(posedge clk) begin for (int i=0;i<8;i++) if (be[i]) m[a].b[i] <= h ? d.h[i/2][7:0] : d.b[i]; q <= m[a]; end endmodule
