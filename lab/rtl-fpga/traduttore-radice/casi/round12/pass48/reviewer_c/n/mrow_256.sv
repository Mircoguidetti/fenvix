// a wide memory written by halves: the half is chosen by a bit, each lane has its enable
module t #(parameter N = 256, W = 8, D = 16) (input logic clk, h, clr, input logic [N/2-1:0] be, input logic [$clog2(D)-1:0] wa, ra, input logic [N/2-1:0][W-1:0] d, output logic [N-1:0][W-1:0] q);
  logic [N-1:0][W-1:0] m [D];
  always_ff @(posedge clk) begin for (int i = 0; i < N/2; i++) begin if (clr) m[wa][i] <= '0; if (be[i]) m[wa][{h, 7'(i)}] <= d[i]; end q <= m[ra]; end
endmodule
