module a4(input clk, input [1:0] b, input bank, input [15:0] d, input we, we2, output logic [15:0] o, p);
 logic [3:0][1:0][7:0][15:0] x; // 1024
 for (genvar g = 0; g < 2; g++) begin : k
 always_ff @(posedge clk) if (we) for (int i = 0; i < 4; i++) x[i][bank][{b, g[0]}] <= d + i;
 end
 assign o = x[1][bank][{b, we}], p = x[d[1:0]][0][1];
endmodule
