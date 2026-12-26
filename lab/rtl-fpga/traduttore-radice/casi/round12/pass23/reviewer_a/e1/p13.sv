//# p13
interface I #(W=4)(input clk); logic [W-1:0] d, q; modport m(input q, output d); modport s(input d, output q); function automatic logic [W-1:0] r(input logic [W-1:0] x); for (int i=0;i<W;i++) r[i] = x[W-1-i]; endfunction endinterface
module dev(I.s i); always_ff @(posedge i.clk) i.q <= i.r(i.d) + 1; endmodule
module t(input clk, input [7:0] a, output [11:0] o); I #(4) i[2:0](clk); dev x[2:0](i); assign i[0].d = a[3:0], i[1].d = a[7:4], i[2].d = i[0].q; assign o = {i[2].q, i[1].q, i[0].q}; endmodule
