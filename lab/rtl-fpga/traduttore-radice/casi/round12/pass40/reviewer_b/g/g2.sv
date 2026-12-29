module g2 #(parameter D=4096,W=32,P=6)(input clk, input [P-1:0] we, input [P-1:0][$clog2(D)-1:0] wa, input [P-1:0][W-1:0] wd, input [1:0][$clog2(D)-1:0] ra, output logic [1:0][W-1:0] rd);
 logic [W-1:0] m [D];
 always_ff @(posedge clk) begin for (int p=0;p<P;p++) if (we[p]) m[wa[p]]<=wd[p]; for (int r=0;r<2;r++) rd[r]<=m[ra[r]]; end
endmodule
