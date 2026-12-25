module s11(input clk, input [7:0] a, b, input [2:0] i, output logic [7:0] y, z, output logic [0:7] u, output logic [15:0] v);
 logic [0:3][1:0] pk; logic [2:9] up; assign pk = a; assign up = b;
 always_comb begin y = {pk[i[1:0]], up[2 +: 3], up[i % 4 + 2 +: 3]}; u = 0; u[i] = 1; u[i -: 2] = a[1:0]; z = pk[1:2] + up[i + 2]; end
 always_ff @(posedge clk) begin v[i*2 +: 2] <= a[1:0]; v[15 - i] <= b[0]; for (int k = 7; k >= 0; k -= 3) v[k] <= a[k] ^ v[k+1]; end
endmodule
