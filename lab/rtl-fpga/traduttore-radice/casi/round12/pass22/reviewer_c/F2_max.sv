// largest of N numbers: a tree of four branches, for any N
module maxn #(parameter N = 16, parameter W = 8)(input [N*W-1:0] d, output [W-1:0] s);
  function [W-1:0] big(input [W-1:0] a, b); big = a > b ? a : b; endfunction
  generate
    if (N == 1) begin : one assign s = d; end
    else if (N == 2) begin : two assign s = big(d[W-1:0], d[2*W-1:W]); end
    else if (N == 3) begin : three assign s = big(big(d[W-1:0], d[2*W-1:W]), d[3*W-1:2*W]); end
    else begin : more
      wire [W-1:0] a, b, c, e;
      maxn #(.N(N/4), .W(W))                 u0(d[(N/4)*W-1:0], a);
      maxn #(.N(N/2 - N/4), .W(W))           u1(d[(N/2)*W-1:(N/4)*W], b);
      maxn #(.N((3*N)/4 - N/2), .W(W))       u2(d[((3*N)/4)*W-1:(N/2)*W], c);
      maxn #(.N(N - (3*N)/4), .W(W))         u3(d[N*W-1:((3*N)/4)*W], e);
      assign s = big(big(a, b), big(c, e));
    end
  endgenerate
endmodule
module top(input clk, input [127:0] d, output logic [7:0] q); wire [7:0] s; maxn #(.N(16)) u(d, s); always_ff @(posedge clk) q <= s; endmodule
