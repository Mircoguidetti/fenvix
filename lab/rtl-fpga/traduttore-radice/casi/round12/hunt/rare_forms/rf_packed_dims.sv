module rf_packed_dims(input clk, input [23:0] a, input [1:0] i, input [2:0] j, output logic [1:0][0:2][3:0] q, output logic [3:0] r, output logic z);
  logic [1:0][0:2][3:0] p; assign p = a; always_ff @(posedge clk) begin q <= p; q[i[0]][1] <= p[1][i == 3 ? 2 : i]; q[0][2][j[1:0]] <= 1; end
  assign r = p[i[1]][j[0]]; assign z = p[1][2][j[1:0]];
endmodule
