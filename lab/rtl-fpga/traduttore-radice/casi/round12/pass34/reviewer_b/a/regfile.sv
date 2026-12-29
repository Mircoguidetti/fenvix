module t #(parameter N=32,W=33)(input logic clk, rst, input logic [1:0] we, input logic [1:0][4:0] wa, input logic [1:0][W-1:0] wd, input logic [2:0][4:0] ra, output logic [2:0][W-1:0] rd, output logic [N-1:0] busy);
 logic [N-1:1][W-1:0] rf; genvar g;
 generate for (g=1; g<N; g++) begin : r always_ff @(posedge clk) if (rst) rf[g] <= W'(g); else if (we[1] && wa[1]==g) rf[g] <= wd[1]; else if (we[0] && wa[0]==g) rf[g] <= wd[0]; end
 for (g=0; g<3; g++) begin : p always_comb begin rd[g] = ra[g]==0 ? '0 : rf[ra[g]]; for (int k=0;k<2;k++) if (we[k] && wa[k]==ra[g] && |ra[g]) rd[g] = wd[k]; end end endgenerate
 always_ff @(posedge clk) if (rst) busy <= '0; else begin busy[wa[0]] <= we[0]; busy[wa[1]] <= ~we[1]; busy[0] <= 1'b0; end
endmodule
