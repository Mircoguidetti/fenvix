
module t36(input clk, input  rst, input [15:0] a, input signed [7:0] s, input [3:0] i, input [2:0] n, input signed [3:0] m, input  c, output logic [15:0] y, output logic [15:0] e);
logic [15:0] q, w; task t(input [3:0] k); q[k] <= c; endtask always_ff @(posedge clk) begin t(i); t(i + 1); end always_ff @(posedge clk) begin w[i] <= c; w[4'(i+1)] <= c; end assign y = q; assign e = w;
endmodule
