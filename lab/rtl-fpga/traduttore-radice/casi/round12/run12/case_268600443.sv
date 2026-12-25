//C clk=2
module case_268600443(input clk, input [7:0] a, b, input [1:0] i, j, input [31:0] e, output logic [47:0] o0);
 logic [15:0] m[4], p; logic [7:0] n[4]; logic [31:0] w[4], q;
 always_ff @(posedge clk) begin m[i] <= {a, b}; n[j] <= e[7:0]; w[i] <= e; p <= e[15:0]; q <= {a, b, a, b}; end
 wire [8:0] t0; assign t0 = m[0][8:0];
 wire [31:0] t1; assign t1 = 32'(n[j] < t0) - 32'(a > 8'd9);
 wire [31:0] t2; assign t2 = 32'(n[j] != q) - 32'(n[j] > 8'd9);
 wire [47:0] t3; assign t3 = {t2, p};
 wire [111:0] t4; assign t4 = {t3, t1, q};
 wire [31:0] t5; assign t5 = 32'(t4 < a) - 32'(n[j] > 8'd9);
 wire [31:0] t6; assign t6 = 32'(t5);
 wire [31:0] t7; assign t7 = t6 >> a[3:0];
 wire [31:0] t8; assign t8 = ~t7;
 wire [39:0] t9; assign t9 = 40'(t8) + 40'(m[i]);
 wire [39:0] t10; assign t10 = t9 >> 10;
 wire [47:0] t11; assign t11 = {t10, n[i]};
 assign o0 = t11;
endmodule
