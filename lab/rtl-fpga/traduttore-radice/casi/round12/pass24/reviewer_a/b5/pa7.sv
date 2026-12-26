module pa7(input clk, input [7:0] a, b, input signed [3:0] s, input signed [7:0] t, input [3:0] n, output e1, e2, e3, e4, e5, output [7:0] o);
logic [7:0] q, r; logic [2:0] k; always_ff @(posedge clk) begin k = 1; q[k] <= a[0]; k = 2; q[k] <= a[1]; q[7:3] <= 0; q[0] <= 1; q[k + 1] <= 1; r <= {4'd0, 1'b1, a[1], a[0], 1'b1}; end assign e1 = q != r; assign {e2,e3,e4,e5} = 0; assign o = 0;
endmodule
