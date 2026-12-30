module b2 #(parameter V = 32, L = 1024)(input clk, input we, input [4:0] wa, input [L/8-1:0] be, input [L-1:0] wd, input [2:0][4:0] ra, output logic [2:0][L-1:0] rd, input [6:0] sh, output logic [L-1:0] ro);
 logic [L-1:0] r [V]; always_ff @(posedge clk) if (we) for (int b = 0; b < L/8; b++) if (be[b]) r[wa][b*8 +: 8] <= wd[b*8 +: 8];
 always_comb for (int p = 0; p < 3; p++) begin rd[p] = r[ra[p]]; if (we && wa == ra[p]) for (int b = 0; b < L/8; b++) if (be[b]) rd[p][b*8 +: 8] = wd[b*8 +: 8]; end
 always_ff @(posedge clk) for (int b = 0; b < L/8; b++) ro[b*8 +: 8] <= rd[0][((b + sh) % (L/8))*8 +: 8];
endmodule
