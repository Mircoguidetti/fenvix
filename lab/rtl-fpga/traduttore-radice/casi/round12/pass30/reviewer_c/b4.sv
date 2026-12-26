module b4(input clk, input [2:0] n, i, input [3:0] d, output logic [3:0] y);
 logic [3:0] q [8:1]; always_ff @(posedge clk) q[i + n] <= d; assign y = q[8];
endmodule
