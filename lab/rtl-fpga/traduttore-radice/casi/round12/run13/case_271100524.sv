//C clk=2
module case_271100524(input clk, input [7:0] a, b, input [1:0] i, j, input [31:0] e, output logic [103:0] o0);
 logic [15:0] m[4], p; logic [7:0] n[4]; logic [31:0] w[4], q;
 always_ff @(posedge clk) begin m[i] <= {a, b}; n[j] <= e[7:0]; w[i] <= e; p <= e[15:0]; q <= {a, b, a, b}; end
 wire [5:0] t0; assign t0 = m[0][8:3];
 wire [29:0] t1; assign t1 = {t0, m[i], b};
 wire [31:0] t2; assign t2 = 32'(t1 < w[i]) - 32'(a > 8'd9);
 wire [55:0] t3; assign t3 = {t2, m[j], n[i]};
 wire [103:0] t4; assign t4 = {t3, p, e};
 wire [103:0] t5; assign t5 = ~t4;
 wire [103:0] t6; assign t6 = ~t5;
 wire [103:0] t7; assign t7 = t6 >> a[3:0];
 assign o0 = t7;
endmodule
