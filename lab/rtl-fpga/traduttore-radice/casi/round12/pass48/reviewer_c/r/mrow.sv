// a wide row of a memory, two half rows chosen by a bit, lanes with byte enables
module t #(parameter N = 64, W = 8, D = 16) (input logic clk, h, input logic [N/2-1:0] be, input logic [$clog2(D)-1:0] wa, ra, input logic [N/2-1:0][W-1:0] d, output logic [N-1:0][W-1:0] q);
  logic [N-1:0][W-1:0] m [D];
  always_ff @(posedge clk) begin for (int i = 0; i < N/2; i++) if (be[i]) m[wa][{h, 5'(i)}] <= d[i]; q <= m[ra]; end
endmodule
