// score boards kept in a packed array of rows of structures, all in loops with a number that changes for the row only
typedef struct packed { logic v; logic [6:0] tag; logic [1:0] mesi; } l_t;
module tm3 #(parameter W=SIZE, S=48)(input logic clk, rst_n, input logic rq, wr, inv, input logic [5:0] s, input logic [6:0] tag, output logic hit, output logic [$clog2(W)-1:0] way, output l_t [S-1:0][W-1:0] t);
  logic [$clog2(W)-1:0] rr; always_comb begin hit = 0; way = rr; for (int w = 0; w < W; w++) if (t[s][w].v && t[s][w].tag == tag) begin hit = 1; way = w; end end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin t <= '0; rr <= 0; end else if (s < S) begin if (rq && !hit) begin t[s][rr].v <= 1; t[s][rr].tag <= tag; t[s][rr].mesi <= {wr, 1'b1}; rr <= rr == W-1 ? 0 : rr + 1; end else if (rq && wr) t[s][way].mesi <= 2'b11; if (inv) for (int w = 0; w < W; w++) if (t[s][w].tag == tag) t[s][w].v <= 0; end
endmodule
