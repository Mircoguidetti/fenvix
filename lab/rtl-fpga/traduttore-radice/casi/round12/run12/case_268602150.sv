//C clk=2
module case_268602150(input clk, input [7:0] a, b, input [1:0] i, j, input [31:0] e, output logic [95:0] o0);
 logic [15:0] m[4], p; logic [7:0] n[4]; logic [31:0] w[4], q;
 always_ff @(posedge clk) begin m[i] <= {a, b}; n[j] <= e[7:0]; w[i] <= e; p <= e[15:0]; q <= {a, b, a, b}; end
 wire [39:0] t0; assign t0 = 40'(m[0]);
 wire [71:0] t1; assign t1 = 72'(m[j]);
 wire [103:0] t2; assign t2 = {t1, m[0], m[j]};
 wire [31:0] t3; assign t3 = 32'(p == b) - 32'(a > 8'd9);
 wire [31:0] t4; assign t4 = 32'(e) * 32'(t3);
 wire [31:0] t5; assign t5 = 32'(t4 < t2) - 32'(n[j] > 8'd9);
 wire [31:0] t6; assign t6 = t5 >> 1;
 wire [71:0] t7; assign t7 = 72'(t6);
 wire [111:0] t8; assign t8 = {t7, n[j], q};
 wire [95:0] t9; assign t9 = 96'({q, t8, m[i]});
 wire [95:0] t10; assign t10 = ~t9;
 always_ff @(posedge clk) o0 <= t10;
endmodule
