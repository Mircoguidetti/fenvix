module t5 #(parameter D=128,R=8,W=4)(input logic clk, input logic [R-1:0][6:0] ra, input logic [W-1:0][6:0] wa, input logic [W-1:0] we, input logic [W-1:0][63:0] wd, output logic [R-1:0][63:0] rd);
 logic [63:0] m [D]; always_ff @(posedge clk) for (int i=0;i<W;i++) if (we[i]) m[wa[i]]<=wd[i];
 always_comb for (int r=0;r<R;r++) begin rd[r]=m[ra[r]]; for (int i=0;i<W;i++) if (we[i]&&wa[i]==ra[r]) rd[r]=wd[i]; end
endmodule
