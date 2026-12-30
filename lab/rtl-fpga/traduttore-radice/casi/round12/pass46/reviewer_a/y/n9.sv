module n9(input clk, rst_n, en, input [7:0] a, b, input signed [7:0] s, t, input [3:0] i, output logic [15:0] q, o);
 logic [15:0] c; assign {c[7:0], c[15:8]} = {a, b} * 2; assign q = c; always_ff @(posedge clk) {o[3:0], o[15:12], o[11:4]} <= {a, b} + o;
endmodule
