// massimo di N numeri larghi W, ad albero con quattro rami e un registro in uscita
module pipe #(parameter int WIDTH = 8, parameter int STAGES = 1)(input clk, input [WIDTH-1:0] d, output logic [WIDTH-1:0] q);
  always_ff @(posedge clk) q <= d;
endmodule
module maxtree #(parameter N = 16, parameter W = 8)(input clk, input [N*W-1:0] d, output [W-1:0] q);
  generate
    if (N == 1) begin : one
      assign q = d;
    end else if (N == 2) begin : two
      wire [W-1:0] m = d[W-1:0] > d[2*W-1:W] ? d[W-1:0] : d[2*W-1:W];
      pipe #(.WIDTH(W)) p(clk, m, q);
    end else begin : four
      wire [3:0][W-1:0] x; wire [W-1:0] l, h;
      maxtree #(.N(N/4), .W(W)) a(clk, d[0 +: (N/4)*W], x[0]);
      maxtree #(.N(N/4), .W(W)) b(clk, d[(N/4)*W +: (N/4)*W], x[1]);
      maxtree #(.N(N/4), .W(W)) c(clk, d[(N/2)*W +: (N/4)*W], x[2]);
      maxtree #(.N(N/4), .W(W)) e(clk, d[(3*N/4)*W +: (N/4)*W], x[3]);
      assign l = x[0] > x[1] ? x[0] : x[1]; assign h = x[2] > x[3] ? x[2] : x[3];
      pipe #(.WIDTH(W)) p(clk, l > h ? l : h, q);
    end
  endgenerate
endmodule
module top(input clk, input [127:0] d, output [7:0] q); maxtree #(.N(16), .W(8)) u(clk, d, q); endmodule
