//C clk=2
module case_268601040(input clk, input [7:0] a, b, input [1:0] i, j, input [31:0] e, output logic [31:0] o0);
 logic [15:0] m[4], p; logic [7:0] n[4]; logic [31:0] w[4], q;
 always_ff @(posedge clk) begin m[i] <= {a, b}; n[j] <= e[7:0]; w[i] <= e; p <= e[15:0]; q <= {a, b, a, b}; end
 wire [15:0] t0; assign t0 = 16'(p) * 16'(p);
 wire [31:0] t1; assign t1 = 32'(t0 != m[j]) - 32'(n[j] > 8'd9);
 wire [31:0] t2; assign t2 = ~w[i];
 wire [95:0] t3; assign t3 = {e, t2, w[i]};
 wire [95:0] t4; assign t4 = 96'({t3, q});
 wire [31:0] t5; assign t5 = 32'(t4 < m[j]) - 32'(a > 8'd9);
 wire [31:0] t6; assign t6 = t5 >> 6;
 wire [31:0] t7; assign t7 = ~t6;
 wire [31:0] t8; assign t8 = 32'(m[0] < m[j]) - 32'(n[j] > 8'd9);
 wire [31:0] t9; assign t9 = t7 >> i;
 wire [31:0] t10; assign t10 = 32'(t9 == e) - 32'(a > 8'd9);
 always_ff @(posedge clk) o0 <= t10;
endmodule
