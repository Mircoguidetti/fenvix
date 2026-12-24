module t(input clk, input [7:0] a, input [2:0] i, input s, output logic [7:0] y, z, output logic [15:0] w);
 logic [0:7] r; logic [7:0][0:1] q; logic [0:3][7:0] m;
 always_ff @(posedge clk) begin r[i] <= s; r[i +: 2] <= a[1:0]; q[i][s] <= a[3]; m[i[1:0]][i -: 2] <= a[5:4]; end
 assign y = r; assign z = {q[i], r[i -: 3], r[2:4]}; assign w = {>>4{m[1:2]}};
endmodule
