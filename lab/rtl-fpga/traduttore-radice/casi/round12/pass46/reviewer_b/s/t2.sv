// latch based register file, clock gating per row in a generate, one-hot read mux
module t2 #(R=8, W=16) (input clk, rst_n, input we, input [2:0] wa, input [W-1:0] wd, input [2:0] ra, input scan_en, output logic [W-1:0] rd);
 logic [W-1:0] mem [R]; logic [W-1:0] wdq; logic [R-1:0] en, gclk; 
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) wdq <= '0; else if (we) wdq <= wd;
 for (genvar r = 0; r < R; r++) begin : row logic l; always_latch if (!clk) l = scan_en | (we && wa == r); assign gclk[r] = clk & l; always_latch if (gclk[r]) mem[r] = wdq; end
 always_comb begin rd = '0; for (int r = 0; r < R; r++) rd |= {W{ra == r}} & mem[r]; end
endmodule
