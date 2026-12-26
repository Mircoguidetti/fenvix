module s1(input clk, input [2:0] n, input [7:0] a, output [15:0] o [8]);
  typedef struct packed {logic [3:0] h; logic [3:0] l;} s_t; s_t v; assign v = a; wire [2:0] z = 3'd2; wire [3:0] zz = 0;
  assign o[0] = v[9:6] + z; assign o[1] = v[9:6] * z; assign o[2] = (v[8] ? 3 : z) + zz; assign o[3] = v[6 +: 4] - z; assign o[4] = {v[9:6], z}; assign o[5] = v[9:6] == zz; assign o[6] = v[z+6] ? 1 : 2; assign o[7] = v[z*3 +: 3] | z;
endmodule
