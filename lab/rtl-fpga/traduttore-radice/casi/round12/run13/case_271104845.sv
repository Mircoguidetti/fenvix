//C clk=2
module case_271104845(input clk, input [7:0] a, b, input [1:0] i, j, input [31:0] e, output logic [79:0] o0, output logic [63:0] o1);
 logic [15:0] m[4], p; logic [7:0] n[4]; logic [31:0] w[4], q;
 always_ff @(posedge clk) begin m[i] <= {a, b}; n[j] <= e[7:0]; w[i] <= e; p <= e[15:0]; q <= {a, b, a, b}; end
 wire [31:0] t0; assign t0 = {n[j], a, m[j]};
 wire [15:0] t1; assign t1 = m[0] >> a[3:0];
 wire [39:0] t2; assign t2 = {t1, n[j], m[i]};
 wire [31:0] t3; assign t3 = 32'(m[j] == t2) - 32'(a > 8'd9);
 wire [31:0] t4; assign t4 = 32'(t3 == q) - 32'(a > 8'd9);
 wire [79:0] t5; assign t5 = {t4, m[0], w[i]};
 wire [79:0] t6; assign t6 = t5 >> a[3:0];
 wire [63:0] t7; assign t7 = {e, m[j], m[j]};
 assign o0 = t6;
 always_ff @(posedge clk) o1 <= t7;
endmodule
