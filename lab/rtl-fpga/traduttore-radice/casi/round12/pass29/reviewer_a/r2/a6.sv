module a6(input clk, input [1:0] i, input [1:0] j, input [7:0] a, input e, input [31:0] w, output logic [7:0] o, output logic [7:0] o2);
  logic [7:0] t [4][4]; logic [7:0] u [4]; always_comb for (int k=0;k<4;k++) u[k]=w[k*8+:8]; always_ff @(posedge clk) {t[0][0], t[0][1]} <= {u[1], u[0]}; assign o=t[0][i], o2=t[1][j];
endmodule
