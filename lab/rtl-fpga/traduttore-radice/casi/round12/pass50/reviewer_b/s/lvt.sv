module lvt #(parameter N=SIZE, D=32, W=32)(input logic clk, input logic [N-1:0] we, input logic [N-1:0][4:0] wa, input logic [N-1:0][W-1:0] wd, input logic [2*N-1:0][4:0] ra, output logic [2*N-1:0][W-1:0] rd);
  logic [$clog2(N)-1:0] t [D]; logic [N-1:0][2*N-1:0][W-1:0] q; for (genvar w = 0; w < N; w++) for (genvar r = 0; r < 2*N; r++) begin : b logic [W-1:0] m [D]; always_ff @(posedge clk) if (we[w]) m[wa[w]] <= wd[w]; assign q[w][r] = m[ra[r]]; end
  always_ff @(posedge clk) for (int w = 0; w < N; w++) if (we[w]) t[wa[w]] <= w; always_comb for (int r = 0; r < 2*N; r++) begin rd[r] = q[t[ra[r]]][r]; end
endmodule
