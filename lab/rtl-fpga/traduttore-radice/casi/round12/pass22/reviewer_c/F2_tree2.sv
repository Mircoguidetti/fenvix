module tree2 #(parameter N = 8, parameter W = 8, parameter L = (N + 1) / 2, parameter R = N - (N + 1) / 2)(input [N*W-1:0] d, output [W-1:0] s);
  generate
    if (N == 1) assign s = d;
    else if (L == R) begin : even wire [W-1:0] a, b; tree2 #(.N(L), .W(W)) l(d[L*W-1:0], a); tree2 #(.N(R), .W(W)) r(d[N*W-1:L*W], b); assign s = a > b ? a : b; end
    else begin : odd wire [W-1:0] a, b; tree2 #(.N(L), .W(W)) l(d[L*W-1:0], a); tree2 #(.N(R), .W(W)) r(d[N*W-1:L*W], b); assign s = a > b ? a : b; end
  endgenerate
endmodule
module top(input clk, input [63:0] d, output logic [7:0] q); wire [7:0] s; tree2 #(.N(8)) u(d, s); always_ff @(posedge clk) q <= s; endmodule
