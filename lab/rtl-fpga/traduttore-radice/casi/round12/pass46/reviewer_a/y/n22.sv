module n22(input clk, rst_n, en, input [7:0] a, b, input signed [7:0] s, t, input [3:0] i, output logic [15:0] q, o);
 logic [15:0] l1, l2; always_latch if (!clk) l1 = {a, b}; always_latch if (clk) l2 = l1 + 1; assign q = l2; always_ff @(posedge clk) o <= l1;
endmodule
