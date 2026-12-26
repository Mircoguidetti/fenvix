
module t46(input clk, input  rst, input [15:0] a, input signed [7:0] s, input [3:0] i, input [2:0] n, input signed [3:0] m, input  c, output logic [15:0] y, output logic [15:0] e);
logic [15:0] q, w; logic f; always_ff @(posedge clk) begin f <= ~f; end wire ck2 = f; always_ff @(posedge ck2) q <= a; logic [15:0] wd; always_ff @(posedge clk) if (!f) w <= a; assign y = 0; assign e = 0;
endmodule
