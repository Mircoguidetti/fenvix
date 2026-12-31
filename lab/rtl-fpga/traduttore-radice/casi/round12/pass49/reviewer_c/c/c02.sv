//C c02 clk=2
// byte lanes: one process per lane, one of few banks chosen by a register, read by another port
module c02 #(parameter L = 8, B = 4, D = 8)(input clk, input [L-1:0] we, input [$clog2(D)-1:0] wa, ra, input [L-1:0][1:0] bk, input [1:0] rb, input [L-1:0][7:0] d, output logic [L-1:0][7:0] q, output logic [L*8-1:0] raw, output logic [7:0] par);
  logic [B-1:0][L-1:0][7:0] m [D];
  for (genvar i = 0; i < L; i++) begin : g
    always_ff @(posedge clk) if (we[i]) m[wa][bk[i]][i] <= d[i];
    always_ff @(posedge clk) q[i] <= m[ra][rb][i];
  end
  always_comb begin raw = m[ra][bk[0]]; par = '0; for (int i = 0; i < D; i++) par ^= m[i][rb][i % L]; end
endmodule
