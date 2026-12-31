interface bus_if #(parameter A=4,D=8)(input logic clk); logic [A-1:0] a; logic [D-1:0] w, r; logic we, re; modport m(output a,w,we,re, input r); modport s(input a,w,we,re, output r); endinterface
module mem_s #(parameter A=4,D=8)(bus_if.s b); logic [D-1:0] m [1<<A]; always_ff @(posedge b.clk) begin if (b.we) m[b.a]<=b.w; if (b.re) b.r<=m[b.a]; end endmodule
module t(input clk, input [1:0][3:0] a, input [7:0] d, input [1:0] we, output logic [7:0] q0, q1);
 bus_if b [2] (clk); for (genvar i=0;i<2;i++) begin mem_s s(b[i]); assign b[i].a=a[i], b[i].w=d+8'(i), b[i].we=we[i], b[i].re=~we[i]; end assign q0=b[0].r, q1=b[1].r;
endmodule
