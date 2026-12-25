//C clk=2
module case_268602282(input clk, input [7:0] a, b, input [1:0] i, j, input [31:0] e, output logic [9:0] o0);
 logic [15:0] m[4], p; logic [7:0] n[4]; logic [31:0] w[4], q;
 always_ff @(posedge clk) begin m[i] <= {a, b}; n[j] <= e[7:0]; w[i] <= e; p <= e[15:0]; q <= {a, b, a, b}; end
 wire [31:0] t0; assign t0 = 32'(e);
 wire [31:0] t1; assign t1 = ~t0;
 wire [63:0] t2; assign t2 = 64'(t1);
 wire [71:0] t3; assign t3 = {t2, a};
 wire [25:0] t4; assign t4 = w[i][31:6];
 wire [25:0] t5; assign t5 = t4 >> a[3:0];
 wire [39:0] t6; assign t6 = 40'(t5) & 40'(m[i]);
 wire [63:0] t7; assign t7 = 64'(w[i]);
 wire [103:0] t8; assign t8 = {t7, w[i], a};
 wire [31:0] t9; assign t9 = 32'(t8 < b) - 32'(a > 8'd9);
 wire [31:0] t10; assign t10 = t9 >> i;
 wire [1:0] t11; assign t11 = t10[31:30];
 wire [9:0] t12; assign t12 = {b, t11};
 assign o0 = t12;
endmodule
