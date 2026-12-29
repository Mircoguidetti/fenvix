module rr #(parameter int N = 5)(input logic clk, rst, input logic [N-1:0] req, input logic adv, output logic [N-1:0] gnt, output logic [$clog2(N)-1:0] idx);
  logic [N-1:0] mask, mreq, g0, g1;
  assign mreq = req & mask;
  assign g0 = req & (~req + 1'b1); assign g1 = mreq & -mreq;
  assign gnt = |mreq ? g1 : g0;
  always_comb begin idx = '0; for (int i = 0; i < N; i++) if (gnt[i]) idx |= $bits(idx)'(i); end
  always_ff @(posedge clk) if (rst) mask <= '1; else if (adv && |req) mask <= ~((gnt - 1'b1) | gnt);
endmodule
module t(input clk, rst, input [4:0] req, input adv, input [4:0][15:0] d, output [4:0] g, output [2:0] i, output logic [15:0] q, output logic [7:0] age [5]);
  rr #(5) u(.clk, .rst, .req, .adv, .gnt(g), .idx(i));
  always_ff @(posedge clk) if (rst) q <= 0; else if (adv & |req) q <= d[i];
  for (genvar k = 0; k < 5; k++) begin : ag
    always_ff @(posedge clk) if (rst || g[k]) age[k] <= 0; else if (req[k] && age[k] != 8'hff) age[k] <= age[k] + 1;
  end
endmodule
