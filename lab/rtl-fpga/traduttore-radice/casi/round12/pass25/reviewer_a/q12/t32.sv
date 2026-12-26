
module t32(input clk, input  rst, input [15:0] a, input signed [7:0] s, input [3:0] i, input [2:0] n, input signed [3:0] m, input  c, output logic [15:0] y, output logic [15:0] e);
logic [15:0] q, w; wire g; assign g = clk & c; always @(posedge clk) q <= {15'b0, $past(c)}; logic z; always @(posedge clk) begin z <= c; w <= z; end assign y = q; assign e = w;
endmodule
