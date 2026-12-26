
module t49(input clk, input  rst, input [15:0] a, input signed [7:0] s, input [3:0] i, input [2:0] n, input signed [3:0] m, input  c, output logic [15:0] y, output logic [15:0] e);
logic [15:0] q, w; logic rq; always_ff @(posedge clk) rq <= rst; always_ff @(posedge clk or posedge rq) if (rq) q <= 0; else q <= q + 1; logic r2; always_ff @(posedge clk) begin if (rst) w <= 0; else if (r2) w <= 0; else w <= w + 1; r2 <= rst; end assign y = q; assign e = w;
endmodule
