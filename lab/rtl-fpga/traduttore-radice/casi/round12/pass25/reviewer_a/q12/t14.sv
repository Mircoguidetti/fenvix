
module t14(input clk, input  rst, input [15:0] a, input signed [7:0] s, input [3:0] i, input [2:0] n, input signed [3:0] m, input  c, output logic [15:0] y, output logic [15:0] e);
logic [15:0] q, w; always_ff @(posedge clk) begin for (int j = 0; j < 4; j++) begin automatic logic [7:0] t = a[j*4 +: 4]; t += 1; q[j*4 +: 4] <= t; end end always_ff @(posedge clk) w <= {4'(a[15:12]+1), 4'(a[11:8]+1), 4'(a[7:4]+1), 4'(a[3:0]+1)}; assign y = q; assign e = w;
endmodule
