module c05(input clk, input [1:0] wb, rb, input [6:0] wa, ra, input we, input [15:0] wd, input [1:0] ben, output logic [15:0] rd, output logic [3:0][15:0] all);
 logic [1:0][7:0] m [4][0:99]; logic [15:0] q [4];
 always_ff @(posedge clk) begin if (we) for (int b=0;b<2;b++) if (ben[b]) m[wb][wa][b] <= wd[b*8+:8]; for (int i=0;i<4;i++) q[i] <= m[i][ra]; rd <= m[rb][ra]; end
 always_comb foreach (q[i]) all[i]=q[i];
endmodule
