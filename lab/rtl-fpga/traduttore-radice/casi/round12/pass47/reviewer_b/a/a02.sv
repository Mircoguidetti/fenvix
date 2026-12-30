// matrix arbiter with lock, plus weighted deficit round robin
module a02 #(parameter N = 6) (input clk, input rst, input [N-1:0] req, input [N-1:0] lock, input ack, input [N*3-1:0] weight, output reg [N-1:0] gnt, output [N-1:0] wgnt, output reg [2:0] idx);
  reg [N-1:0] pri [0:N-1];
  reg [N-1:0] held; integer i, j; reg k;
  always @* begin
    gnt = {N{1'b0}};
    for (i = 0; i < N; i = i + 1) begin k = req[i];
      for (j = 0; j < N; j = j + 1) if (j != i) k = k & ~(req[j] & pri[j][i]);
      gnt[i] = k; end
    if (|(held & req)) gnt = held & req;
    casez (gnt) 6'b?????1: idx = 0; 6'b????10: idx = 1; 6'b???100: idx = 2; 6'b??1000: idx = 3; 6'b?10000: idx = 4; 6'b100000: idx = 5; default: idx = 7; endcase
  end
  always @(posedge clk) if (rst) begin held <= 0; for (i = 0; i < N; i = i + 1) for (j = 0; j < N; j = j + 1) pri[i][j] <= i < j; end
    else if (ack && |gnt) begin held <= gnt & lock;
      for (i = 0; i < N; i = i + 1) if (gnt[i]) begin pri[i] <= 0; for (j = 0; j < N; j = j + 1) if (j != i) pri[j][i] <= 1'b1; end end
  reg [3:0] credit [N-1:0]; reg [2:0] cur;
  wire [N-1:0] can; genvar g;
  generate for (g = 0; g < N; g = g + 1) begin : c assign can[g] = req[g] && credit[g] != 0; end endgenerate
  function [2:0] nxt(input [2:0] c, input [N-1:0] v); integer q; reg f; begin nxt = c; f = 0; for (q = 1; q <= N; q = q + 1) if (!f && v[(c + q) % N]) begin nxt = (c + q) % N; f = 1; end end endfunction
  assign wgnt = can[cur] ? 6'b1 << cur : 0;
  always @(posedge clk) if (rst) begin cur <= 0; for (i = 0; i < N; i = i + 1) credit[i] <= weight[i*3 +: 3] + 1; end
    else begin if (can[cur]) begin credit[cur] <= credit[cur] - 1; if (credit[cur] == 1) cur <= nxt(cur, can); end else cur <= nxt(cur, can);
      if (can == 0) for (i = 0; i < N; i = i + 1) credit[i] <= weight[i*3 +: 3] + 1; end
endmodule
