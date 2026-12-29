// flat wide memory-like scratch: packed 2D regs with variable index per lane, scatter / gather
module h2 #(parameter int N = 16, D = 16)(input logic clk, input logic [N-1:0] we, input logic [N-1:0][$clog2(D)-1:0] wa, ra, input logic [N-1:0][15:0] wd, output logic [N-1:0][15:0] rd);
  logic [D-1:0][15:0] m;
  always_ff @(posedge clk) for (int i=0;i<N;i++) if (we[i]) m[wa[i]] <= wd[i];
  always_ff @(posedge clk) for (int i=0;i<N;i++) rd[i] <= m[ra[i]];
endmodule
