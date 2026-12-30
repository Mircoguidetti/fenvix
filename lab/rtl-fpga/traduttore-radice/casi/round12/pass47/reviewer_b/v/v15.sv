// simple dual port ram with byte enable, registered output and bypass, read first and write first ports, mixed widths
module v15 #(parameter AW=4)(input logic clk, input logic [1:0] we, input logic [AW-1:0] wa, ra, input logic [15:0] d, input logic [AW:0] ba, output logic [15:0] rf, wf, by, output logic [7:0] nb, input logic bw, input logic [7:0] bd);
  logic [1:0][7:0] m [2**AW], m2 [2**AW]; logic [AW-1:0] ra_q; logic [15:0] d_q; logic [1:0] f;
  always_ff @(posedge clk) begin for (int i=0;i<2;i++) if (we[i]) m[wa][i] <= d[i*8+:8]; rf <= m[ra]; f <= we & {2{wa == ra}}; d_q <= d; end
  always_comb for (int i=0;i<2;i++) by[8*i+:8] = f[i] ? d_q[8*i+:8] : rf[8*i+:8];
  always @(posedge clk) begin if (bw) m2[ba[AW:1]][ba[0]] = bd; nb <= m2[ba[AW:1]][~ba[0]]; ra_q <= ra; end assign wf = m2[ra_q];
endmodule
