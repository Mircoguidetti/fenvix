//C clk=2
module case_271100560(input clk, input [7:0] a, b, input [1:0] i, j, input [31:0] e, output logic [95:0] o0);
 logic [15:0] m[4], p; logic [7:0] n[4]; logic [31:0] w[4], q;
 always_ff @(posedge clk) begin m[i] <= {a, b}; n[j] <= e[7:0]; w[i] <= e; p <= e[15:0]; q <= {a, b, a, b}; end
 wire [31:0] t0; assign t0 = w[i] >> 11;
 wire [31:0] t1; assign t1 = 32'(m[0] == t0) - 32'(n[j] > 8'd9);
 wire [31:0] t2; assign t2 = 32'(n[j] != t1) - 32'(a > 8'd9);
 wire [31:0] t3; assign t3 = 32'(t2) - 32'(m[0]);
 wire [31:0] t4; assign t4 = t3 >> i;
 wire [7:0] t5; assign t5 = n[j] >> 5;
 wire [31:0] t6; assign t6 = 32'(t5 != m[i]) - 32'(a > 8'd9);
 wire [31:0] t7; assign t7 = ~t6;
 wire [15:0] t8; assign t8 = ~p;
 wire [79:0] t9; assign t9 = {t7, t8, q};
 wire [79:0] t10; assign t10 = t9 >> i;
 wire [95:0] t11; assign t11 = {m[0], t10};
 wire [95:0] t12; assign t12 = ~t11;
 always_ff @(posedge clk) o0 <= t12;
endmodule
