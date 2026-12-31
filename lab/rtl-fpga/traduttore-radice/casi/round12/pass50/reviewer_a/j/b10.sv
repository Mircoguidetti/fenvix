module t(input clk, rst_n, input [3:0] r, output logic [3:0] g); 
 logic [3:0] st; logic [1:0] p; always_comb begin g = 4'b0; for (int i=0;i<4;i++) begin logic [1:0] j; j = p + 2'(i); if (r[j] && ~|g) g[j]=1'b1; end end
 always_ff @(posedge clk or negedge rst_n) if (~rst_n) p<=0; else for (int i=0;i<4;i++) if (g[i]) p<=2'(i+1);
endmodule
