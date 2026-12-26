module r8(input clk, input [1:0] w, input [1:0] a, input [7:0] d, output logic [7:0] q, q2);
 logic [7:0] m [2][300]; logic [7:0] s [2][300];
 always @(posedge clk) begin for (int k = 0; k < 2; k++) s[k] <= m[1-k]; m[w[0]][a] <= d; q <= s[0][a]; q2 <= s[1][a]; end
endmodule
