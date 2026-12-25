//C clk=2
module case_271101692(input clk, input [7:0] a, b, input [1:0] i, j, input [31:0] e, output logic [119:0] o0);
 logic [15:0] m[4], p; logic [7:0] n[4]; logic [31:0] w[4], q;
 always_ff @(posedge clk) begin m[i] <= {a, b}; n[j] <= e[7:0]; w[i] <= e; p <= e[15:0]; q <= {a, b, a, b}; end
 wire [31:0] t0; assign t0 = 32'(n[j]);
 wire [71:0] t1; assign t1 = 72'(t0);
 wire [31:0] t2; assign t2 = 32'(t1);
 wire [7:0] t3; assign t3 = b >> i;
 wire [31:0] t4; assign t4 = 32'(t3 != b) - 32'(a > 8'd9);
 wire [39:0] t5; assign t5 = 40'(t4);
 wire [63:0] t6; assign t6 = 64'(t5);
 wire [95:0] t7; assign t7 = {t6, m[j], p};
 wire [103:0] t8; assign t8 = {t7, a};
 wire [31:0] t9; assign t9 = 32'(t8 < m[0]) - 32'(n[j] > 8'd9);
 wire [71:0] t10; assign t10 = {t9, w[i], a};
 wire [119:0] t11; assign t11 = {t10, q, m[0]};
 wire [119:0] t12; assign t12 = t11 >> a[3:0];
 assign o0 = t12;
endmodule
