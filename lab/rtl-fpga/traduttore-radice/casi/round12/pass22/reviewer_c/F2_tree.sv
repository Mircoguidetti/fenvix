// adder tree that divides itself in four
module tree4 #(parameter N = 16, parameter W = 8)(input [N*W-1:0] d, output [W-1:0] s);
  generate
    if (N == 1) assign s = d;
    else if (N == 2) assign s = d[W-1:0] + d[2*W-1:W];
    else if (N == 3) assign s = d[W-1:0] + d[2*W-1:W] + d[3*W-1:2*W];
    else begin
      wire [W-1:0] a, b, c, e;
      tree4 #(.N(N/4), .W(W)) u0(d[(N/4)*W-1:0], a);
      tree4 #(.N(N/4), .W(W)) u1(d[2*(N/4)*W-1:(N/4)*W], b);
      tree4 #(.N(N/4), .W(W)) u2(d[3*(N/4)*W-1:2*(N/4)*W], c);
      tree4 #(.N(N - 3*(N/4)), .W(W)) u3(d[N*W-1:3*(N/4)*W], e);
      assign s = a + b + c + e;
    end
  endgenerate
endmodule
module top(input clk, input [127:0] d, output logic [7:0] q); wire [7:0] s; tree4 #(.N(16)) u(d, s); always_ff @(posedge clk) q <= s; endmodule
