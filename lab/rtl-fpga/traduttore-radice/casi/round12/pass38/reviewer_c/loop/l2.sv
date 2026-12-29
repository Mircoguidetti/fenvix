module fa(input logic a, b, c, output logic s, o); assign s = a^b^c; assign o = a&b | c&(a^b); endmodule
module l2 #(parameter N=16)(input logic clk, input logic [N-1:0] a, b, input logic ci, sub, output logic [N-1:0] s, output logic co, v); logic [N:0] c; logic [N-1:0] t; assign c[0] = ci ^ sub;
  for (genvar i=0;i<N;i++) fa u(a[i], b[i]^sub, c[i], t[i], c[i+1]); always_ff @(posedge clk) begin s <= t; co <= c[N]; v <= c[N]^c[N-1]; end endmodule
