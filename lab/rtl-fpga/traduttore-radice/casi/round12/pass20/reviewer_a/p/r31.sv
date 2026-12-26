
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [7:0] x; always_ff @(posedge clk) case (1'b1) a[0]: x <= 1; a[1]: x <= 2; a[2]: x <= 3; default: x <= 0; endcase logic [7:0] y; always_ff @(posedge clk) y <= a[0] ? 1 : a[1] ? 2 : a[2] ? 3 : 0; assign o = x; assign e = y;
endmodule
