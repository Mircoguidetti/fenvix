//C clk=2
module case_268602322(input clk, input [7:0] a, b, input [1:0] i, j, input [31:0] e, output logic [31:0] o0);
 logic [15:0] m[4], p; logic [7:0] n[4]; logic [31:0] w[4], q;
 always_ff @(posedge clk) begin m[i] <= {a, b}; n[j] <= e[7:0]; w[i] <= e; p <= e[15:0]; q <= {a, b, a, b}; end
 wire [31:0] t0; assign t0 = 32'(a) - 32'(p);
 wire [31:0] t1; assign t1 = ~t0;
 wire [31:0] t2; assign t2 = t1 >> i;
 wire [71:0] t3; assign t3 = 72'(t2);
 wire [31:0] t4; assign t4 = 32'(m[j] < t3) - 32'(n[j] > 8'd9);
 wire [39:0] t5; assign t5 = 40'(m[0]) + 40'(p);
 wire [71:0] t6; assign t6 = 72'(e);
 wire [39:0] t7; assign t7 = 40'(q) ^ 40'(t6);
 wire [31:0] t8; assign t8 = t4 >> a[3:0];
 wire [79:0] t9; assign t9 = {n[i], t7, t8};
 wire [87:0] t10; assign t10 = {t9, n[i]};
 wire [31:0] t11; assign t11 = 32'(t10) + 32'(m[j]);
 assign o0 = t11;
endmodule
