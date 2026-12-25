//C clk=2
module case_268601935(input clk, input [7:0] a, b, input [1:0] i, j, input [31:0] e, output logic [39:0] o0);
 logic [15:0] m[4], p; logic [7:0] n[4]; logic [31:0] w[4], q;
 always_ff @(posedge clk) begin m[i] <= {a, b}; n[j] <= e[7:0]; w[i] <= e; p <= e[15:0]; q <= {a, b, a, b}; end
 wire [31:0] t0; assign t0 = 32'(m[0] < e) - 32'(a > 8'd9);
 wire [47:0] t1; assign t1 = {t0, n[j], b};
 wire [63:0] t2; assign t2 = 64'(t1) + 64'(a);
 wire [71:0] t3; assign t3 = {t2, n[i]};
 wire [31:0] t4; assign t4 = 32'(t3 < e) - 32'(a > 8'd9);
 wire [20:0] t5; assign t5 = t4[31:11];
 wire [20:0] t6; assign t6 = t5 >> i;
 wire [36:0] t7; assign t7 = {p, t6};
 wire [44:0] t8; assign t8 = {t7, b};
 wire [31:0] t9; assign t9 = t8[44:13];
 wire [39:0] t10; assign t10 = {t9, a};
 assign o0 = t10;
endmodule
