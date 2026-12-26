module r3(input clk, input [1:0] w, input [1:0] a, input [7:0] d, output logic [7:0] q, q2, z);
 logic [7:0] m [2][300];
 logic [7:0] n [2][300];
 always_ff @(posedge clk) begin m[0][a] = d; m[1] = m[0]; m[0][a+1] = q; m[0] = m[1]; q <= m[1][a+1]; q2 <= m[0][a]; if (w == 2) n[1] <= m[1]; if (w == 1) n[1][5] <= d; if (w == 0) n[0] = n[1]; z <= n[w[0]][a+4]; end
endmodule
