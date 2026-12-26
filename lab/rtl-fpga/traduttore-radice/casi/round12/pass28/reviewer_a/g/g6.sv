//C clk=2
module g6(input clk, input [15:0] a, output logic [7:0] y, z, w, u);
 logic [0:7] v; assign v = a; logic [9:2] x; assign x = a; logic [3:0][3:0] m; assign m = a; logic [0:3][3:0] n; assign n = a;
 assign y = v[5 +: 6]; assign z = x[0 +: 5]; assign w = m[3 +: 2]; assign u = n[3 +: 2];
endmodule
