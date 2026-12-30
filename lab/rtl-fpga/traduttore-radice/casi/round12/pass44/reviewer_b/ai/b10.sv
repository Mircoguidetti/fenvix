module b10 #(parameter N=32)(input clk, input [3:0] we, input [3:0][$clog2(N)-1:0] wa, ra, input [3:0][31:0] wd, output logic [3:0][31:0] rd);
 logic [31:0] m [N];
 always_ff @(posedge clk) begin for (int p=0;p<4;p++) if (we[p]) m[wa[p]] <= wd[p]; for (int p=0;p<4;p++) begin rd[p] <= m[ra[p]]; for (int w=0;w<4;w++) if (we[w] && wa[w]==ra[p]) rd[p] <= wd[w]; end end
endmodule
