module a3(input clk, input [2:0] b, input bank, input [15:0] d, input we, we2, output logic [15:0] o, p);
 logic [3:0][1:0][7:0][15:0] x; // 1024
 always_ff @(posedge clk) if (we) for (int i = 0; i < 4; i++) x[i][bank][b] <= d + i;
 always_ff @(posedge clk) if (we2) for (int i = 0; i < 4; i++) x[i][0][i] <= ~d;
 assign o = x[1][bank][b], p = x[d[1:0]][0][1];
endmodule
