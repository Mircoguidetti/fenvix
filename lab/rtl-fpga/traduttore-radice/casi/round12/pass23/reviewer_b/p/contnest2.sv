module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
always_comb begin y=0; for(int k=0;k<8;k++) begin for(int l=0;l<8;l++) begin if (b[l]) continue; if (l>k) break; y=y+l*k; end if (a[k]) continue; y=y+100; end end
always_comb begin r=0; for(int k=0;k<8;k++) begin for(int l=0;l<=k;l++) if (!b[l]) r=r+l*k; if (!a[k]) r=r+100; end end

endmodule
