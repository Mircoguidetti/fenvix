module regfile #(parameter int NR=3, NW=2, D=16, W=32) (input logic clk, rst_n, input logic [NW-1:0] we, input logic [NW-1:0][$clog2(D)-1:0] wa, input logic [NW-1:0][W-1:0] wd, input logic [NR-1:0][$clog2(D)-1:0] ra, output logic [NR-1:0][W-1:0] rd, input logic [$clog2(D)-1:0] seta, input logic set, output logic [NR-1:0] busy);
  logic [W-1:0] rf [D]; logic [D-1:0] sb, sbn;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin foreach (rf[i]) rf[i] <= '0; end else for (int p=0;p<NW;p++) if (we[p] && wa[p]!='0) rf[wa[p]] <= wd[p];
  always_comb begin sbn = sb; for (int p=0;p<NW;p++) if (we[p]) sbn[wa[p]] = 1'b0; if (set) sbn[seta] = 1'b1; sbn[0]=1'b0; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) sb <= '0; else sb <= sbn;
  always_comb for (int r=0;r<NR;r++) begin rd[r] = rf[ra[r]]; busy[r] = sb[ra[r]]; for (int p=0;p<NW;p++) if (we[p] && wa[p]==ra[r] && |ra[r]) begin rd[r] = wd[p]; busy[r] = 1'b0; end end
endmodule
