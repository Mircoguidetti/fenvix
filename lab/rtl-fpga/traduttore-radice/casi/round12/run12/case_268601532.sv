//C clk=2
module case_268601532(input clk, input [7:0] a, b, input [1:0] i, j, input [31:0] e, output logic [31:0] o0);
 logic [15:0] m[4], p; logic [7:0] n[4]; logic [31:0] w[4], q;
 always_ff @(posedge clk) begin m[i] <= {a, b}; n[j] <= e[7:0]; w[i] <= e; p <= e[15:0]; q <= {a, b, a, b}; end
 wire [23:0] t0; assign t0 = {a, m[0]};
 wire [31:0] t1; assign t1 = 32'(t0 < e) - 32'(n[j] > 8'd9);
 wire [39:0] t2; assign t2 = 40'(t1) & 40'(b);
 wire [31:0] t3; assign t3 = 32'(m[0] != m[0]) - 32'(n[j] > 8'd9);
 wire [11:0] t4; assign t4 = t3[13:2];
 wire [31:0] t5; assign t5 = 32'(t4) | 32'(p);
 wire [71:0] t6; assign t6 = {w[i], t5, a};
 wire [71:0] t7; assign t7 = ~t6;
 wire [111:0] t8; assign t8 = {t7, n[i], e};
 wire [111:0] t9; assign t9 = ~t8;
 wire [31:0] t10; assign t10 = 32'(t9 < a) - 32'(n[j] > 8'd9);
 wire [31:0] t11; assign t11 = t10 >> a[3:0];
 assign o0 = t11;
endmodule
