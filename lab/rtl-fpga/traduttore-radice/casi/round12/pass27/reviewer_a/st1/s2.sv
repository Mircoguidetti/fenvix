module s2(input clk, input [2:0] n, input [7:0] a, output [15:0] o [8]);
  wire [7:0] v = a; wire [2:0] z = 3'd2; wire [3:0] zz = 0; localparam int F [2] = '{3, 7};
  assign o[0] = v[$clog2(100)+:2] + z; assign o[1] = v[$bits(v)] * z; assign o[2] = (v[F[1]+:2] ? 3 : z) + zz; assign o[3] = v[(z == 2 ? 7 : 0) +: 4] - z; assign o[4] = {v[$left(v)+:3], z}; assign o[5] = v[F[1]+:2] == zz; assign o[6] = v[F[z[0]]+z+3] ? 1 : 2; assign o[7] = v[$bits(v)-:3] | z;
endmodule
