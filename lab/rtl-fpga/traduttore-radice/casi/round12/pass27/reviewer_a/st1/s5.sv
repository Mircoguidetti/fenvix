module s5(input clk, input [7:0] a, output logic [15:0] o [6]);
  logic [7:0] v [3]; always_ff @(posedge clk) v[a[1:0]] <= a; wire [1:0] z = 3; wire [3:0] y = 9;
  assign o[0] = v[z] + y; assign o[1] = v[1][y] + z; assign o[2] = v[z][y] * y; assign o[3] = v[0][y -: 3] - z; assign o[4] = {v[2][y-:4], v[z]}; assign o[5] = v[z] == 0 ? z : y;
endmodule
