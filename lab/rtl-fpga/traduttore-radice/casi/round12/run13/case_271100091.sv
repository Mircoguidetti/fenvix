//C clk=2
module case_271100091(input clk, input [7:0] a, b, input [1:0] i, j, input [31:0] e, output logic [119:0] o0);
 logic [15:0] m[4], p; logic [7:0] n[4]; logic [31:0] w[4], q;
 always_ff @(posedge clk) begin m[i] <= {a, b}; n[j] <= e[7:0]; w[i] <= e; p <= e[15:0]; q <= {a, b, a, b}; end
 wire [15:0] t0; assign t0 = 16'(n[j]) * 16'(q);
 wire [55:0] t1; assign t1 = {t0, q, b};
 wire [79:0] t2; assign t2 = {n[j], t1, m[j]};
 wire [79:0] t3; assign t3 = t2 >> a[3:0];
 wire [79:0] t4; assign t4 = ~t3;
 wire [79:0] t5; assign t5 = ~t4;
 wire [31:0] t6; assign t6 = 32'(n[j] == m[j]) - 32'(n[j] > 8'd9);
 wire [111:0] t7; assign t7 = {t6, t5};
 wire [7:0] t8; assign t8 = ~n[j];
 wire [119:0] t9; assign t9 = {t7, n[j]};
 wire [119:0] t10; assign t10 = t9 >> a[3:0];
 wire [119:0] t11; assign t11 = ~t10;
 assign o0 = t11;
endmodule
