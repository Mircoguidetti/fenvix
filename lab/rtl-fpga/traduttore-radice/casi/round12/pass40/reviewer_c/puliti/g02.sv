// 2 write 4 read register file with bypass, priority to port 1
module g02 (input logic clk, input logic [1:0] we, input logic [1:0][4:0] wa, input logic [1:0][63:0] wd, input logic [3:0][4:0] ra, output logic [3:0][63:0] rd);
 logic [63:0] r [31:1];
 always_ff @(posedge clk) for (int p=0;p<2;p++) if (we[p] && wa[p]!=0) r[wa[p]] <= wd[p];
 for (genvar i=0;i<4;i++) always_comb begin rd[i] = ra[i]==0 ? '0 : r[ra[i]]; for (int p=0;p<2;p++) if (we[p] && wa[p]==ra[i] && ra[i]!=0) rd[i]=wd[p]; end
endmodule
