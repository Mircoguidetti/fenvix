module oor1(input clk, input [71:0] d, input [6:0] i, input [3:0] k, input w, output logic [71:0] y, output logic e, g);
 logic [71:0] r; assign y = r; assign e = r == d; assign g = r > d;
 always_ff @(posedge clk) if (w) r[i +: 4] <= k; else r <= r >> 1;
endmodule
