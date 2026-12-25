//C clk=2
module case_268601244(input clk, input [7:0] a, b, input [1:0] i, j, input [31:0] e, output logic [31:0] o0);
 logic [15:0] m[4], p; logic [7:0] n[4]; logic [31:0] w[4], q;
 always_ff @(posedge clk) begin m[i] <= {a, b}; n[j] <= e[7:0]; w[i] <= e; p <= e[15:0]; q <= {a, b, a, b}; end
 wire [7:0] t0; assign t0 = ~n[i];
 wire [31:0] t1; assign t1 = 32'(t0);
 wire [31:0] t2; assign t2 = ~t1;
 wire [31:0] t3; assign t3 = t2 >> 15;
 wire [31:0] t4; assign t4 = 32'(q) + 32'(t3);
 wire [39:0] t5; assign t5 = 40'(t4);
 wire [31:0] t6; assign t6 = 32'(t5 == b) - 32'(n[j] > 8'd9);
 wire [95:0] t7; assign t7 = {t6, e, e};
 wire [31:0] t8; assign t8 = 32'(t7 < e) - 32'(n[j] > 8'd9);
 wire [31:0] t9; assign t9 = t8 >> i;
 assign o0 = t9;
endmodule
