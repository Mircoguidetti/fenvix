//C clk=2
module case_268601091(input clk, input [7:0] a, b, input [1:0] i, j, input [31:0] e, output logic [63:0] o0);
 logic [15:0] m[4], p; logic [7:0] n[4]; logic [31:0] w[4], q;
 always_ff @(posedge clk) begin m[i] <= {a, b}; n[j] <= e[7:0]; w[i] <= e; p <= e[15:0]; q <= {a, b, a, b}; end
 wire [5:0] t0; assign t0 = m[j][10:5];
 wire [15:0] t1; assign t1 = ~m[j];
 wire [55:0] t2; assign t2 = {t1, n[i], w[i]};
 wire [87:0] t3; assign t3 = {w[i], t2};
 wire [31:0] t4; assign t4 = 32'(t3 < n[j]) - 32'(n[j] > 8'd9);
 wire [31:0] t5; assign t5 = t4 >> i;
 wire [71:0] t6; assign t6 = 72'(t5);
 wire [103:0] t7; assign t7 = {t6, m[0], m[j]};
 wire [63:0] t8; assign t8 = 64'(t7);
 always_ff @(posedge clk) o0 <= t8;
endmodule
