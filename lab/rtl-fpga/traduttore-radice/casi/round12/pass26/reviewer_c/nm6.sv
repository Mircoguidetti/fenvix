module nm6(input clk, input [7:0] a [2:0][0:1], output logic [7:0] q [0:1][2:0], output logic [3:0][7:0] r); 
always_ff @(posedge clk) begin for (int i = 0; i < 3; i++) for (int j = 0; j < 2; j++) q[j][i] <= a[i][j]; r <= {a[0][0], a[1][1], a[2][0], q[1][2]}; end endmodule
