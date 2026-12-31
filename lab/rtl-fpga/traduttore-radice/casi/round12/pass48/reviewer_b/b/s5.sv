// register file 2w3r with bypass and scoreboard, unpacked 2-d
module t(input clk, rst_n, input [1:0] we, input [1:0][3:0] wa, input [1:0][15:0] wd, input [2:0][3:0] ra, output logic [2:0][15:0] rd, input iss, input [3:0] ird, output logic [2:0] busy, output logic [15:0] sb);
  logic [15:0] rf[16]; logic [15:0] pend;
  always_ff @(posedge clk or negedge rst_n) begin if (~rst_n) begin rf <= '{default:'0}; pend <= '0; end else begin
    for (int p=0;p<2;p++) if (we[p]) begin rf[wa[p]] <= wd[p]; pend[wa[p]] <= 1'b0; end if (iss && ird != 0) pend[ird] <= 1'b1; rf[0] <= '0; end end
  always_comb foreach (rd[k]) begin rd[k] = rf[ra[k]]; for (int p=0;p<2;p++) if (we[p] && wa[p]==ra[k] && ra[k]!=0) rd[k] = wd[p]; busy[k] = pend[ra[k]] & ~(we[0]&&wa[0]==ra[k]) & ~(we[1]&&wa[1]==ra[k]); end
  assign sb = pend;
endmodule
