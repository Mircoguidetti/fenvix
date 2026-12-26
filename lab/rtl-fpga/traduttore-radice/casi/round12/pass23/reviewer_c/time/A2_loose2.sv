// somma di N numeri larghi W, ad albero: quattro rami se N e' multiplo di 4, tre se e' multiplo di 3, se no due
module pipe #(parameter WIDTH = 8)(input clk, input [WIDTH-1:0] d, output logic [WIDTH-1:0] q);
  always_ff @(posedge clk) q <= d;
endmodule
module addtree #(parameter N = 12, parameter W = 8)(input clk, input [N*W-1:0] d, output [W-1:0] q);
  localparam TAG = {8'(W), 8'(W)};
 localparam MASK = {W{1'b1}};
  generate
    if (N == 1) begin : one
      assign q = d;
    end else if (N % 4 == 0) begin : four
      wire [W-1:0] x0, x1, x2, x3;
      addtree #(.N(N/4), .W(W)) a(clk, d[0 +: (N/4)*W], x0);
      addtree #(.N(N/4), .W(W)) b(clk, d[(N/4)*W +: (N/4)*W], x1);
      addtree #(.N(N/4), .W(W)) c(clk, d[(N/2)*W +: (N/4)*W], x2);
      addtree #(.N(N/4), .W(W)) e(clk, d[(3*N/4)*W +: (N/4)*W], x3);
      pipe #(.WIDTH(W)) p(clk, x0 + x1 + x2 + x3, q);
    end else if (N % 3 == 0) begin : three
      wire [W-1:0] x0, x1, x2;
      addtree #(.N(N/3), .W(W)) a(clk, d[0 +: (N/3)*W], x0);
      addtree #(.N(N/3), .W(W)) b(clk, d[(N/3)*W +: (N/3)*W], x1);
      addtree #(.N(N/3), .W(W)) c(clk, d[(2*N/3)*W +: (N/3)*W], x2);
      pipe #(.WIDTH(W)) p(clk, x0 + x1 + x2, q);
    end else begin : two
      wire [W-1:0] x0, x1;
      addtree #(.N(N/2), .W(W)) a(clk, d[0 +: (N/2)*W], x0);
      addtree #(.N(N - N/2), .W(W)) b(clk, d[(N/2)*W +: (N - N/2)*W], x1);
      pipe #(.WIDTH(W)) p(clk, x0 + x1, q);
    end
  endgenerate
endmodule
module top(input clk, input [95:0] d, output [7:0] q); addtree #(.N(12), .W(8)) u(clk, d, q); endmodule
