//C clk=2
module case_268600513(input clk, input [7:0] a, b, input [1:0] i, j, input [31:0] e, output logic [71:0] o0);
 logic [15:0] m[4], p; logic [7:0] n[4]; logic [31:0] w[4], q;
 always_ff @(posedge clk) begin m[i] <= {a, b}; n[j] <= e[7:0]; w[i] <= e; p <= e[15:0]; q <= {a, b, a, b}; end
 wire [39:0] t0; assign t0 = 40'(m[0]);
 wire [79:0] t1; assign t1 = {t0, n[j], w[i]};
 wire [95:0] t2; assign t2 = {t1, n[j], n[i]};
 wire [31:0] t3; assign t3 = 32'(t2 < m[j]) - 32'(n[j] > 8'd9);
 wire [31:0] t4; assign t4 = 32'(t3 < m[i]) - 32'(a > 8'd9);
 wire [31:0] t5; assign t5 = ~t4;
 wire [31:0] t6; assign t6 = t5 >> 17;
 wire [71:0] t7; assign t7 = {t6, e, n[j]};
 assign o0 = t7;
endmodule
