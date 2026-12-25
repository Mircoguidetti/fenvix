module pa8(input clk, input [7:0] px, input [3:0] s, output logic [15:0] o);
 logic [7:0] l0 [0:639], l1 [0:639]; logic [9:0] x; logic [7:0] w [0:2][0:2]; always_ff @(posedge clk) begin x <= x == 639 ? 0 : x + 1; l0[x] <= px; l1[x] <= l0[x]; for (int i=0;i<3;i++) for (int j=0;j<2;j++) w[i][j] <= w[i][j+1]; w[0][2] <= l1[x]; w[1][2] <= l0[x]; w[2][2] <= px; o <= w[0][0] + 2*w[0][1] + w[0][2] - w[2][0] - 2*w[2][1] - w[2][2]; end
endmodule
