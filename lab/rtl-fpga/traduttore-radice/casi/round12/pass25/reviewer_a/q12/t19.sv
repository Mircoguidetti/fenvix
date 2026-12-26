
module t19(input clk, input  rst, input [15:0] a, input signed [7:0] s, input [3:0] i, input [2:0] n, input signed [3:0] m, input  c, output logic [15:0] y, output logic [15:0] e);
logic [15:0] q, w; always @(posedge clk, posedge rst) if (rst) q <= 5; else if (c) q <= a; always @(posedge clk, posedge rst) q2(); task q2; if (rst) w <= 5; else if (c) w <= a; endtask assign y = q; assign e = w;
endmodule
