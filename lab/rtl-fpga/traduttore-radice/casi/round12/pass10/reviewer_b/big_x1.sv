module x1 #(parameter L=16, W=64)(input clk, input [L-1:0][W-1:0] in, input rev, input [L-1:0] par_in, output logic [W-1:0] q [L], output logic [L-1:0] perr); // lane bit reversal and descrambling
 logic [W-1:0] t [L]; logic [57:0] st [L]; always_comb for (int l=0;l<L;l++) for (int b=0;b<W;b++) t[l][b] = (rev ? in[l][W-1-b] : in[l][b]) ^ st[l][b%58];
 always_ff @(posedge clk) for (int l=0;l<L;l++) begin q[l]<=t[l]; st[l]<=t[l][57:0]; perr[l] <= ^t[l] ^ par_in[l]; end endmodule
