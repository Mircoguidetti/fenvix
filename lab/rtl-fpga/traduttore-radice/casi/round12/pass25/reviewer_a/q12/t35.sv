
module t35(input clk, input  rst, input [15:0] a, input signed [7:0] s, input [3:0] i, input [2:0] n, input signed [3:0] m, input  c, output logic [15:0] y, output logic [15:0] e);
logic [15:0] q, w; task automatic t(input [15:0] p, output logic [15:0] z); z = p + 1; endtask always_ff @(posedge clk) begin t(a, q); end always_ff @(posedge clk) w <= a + 1; assign y = q; assign e = w;
endmodule
