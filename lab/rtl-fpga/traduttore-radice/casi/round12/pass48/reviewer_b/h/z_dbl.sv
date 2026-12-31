module t(input clk, rst_n, en, we, input [3:0] a, b, input [7:0] d, e, output logic [7:0] q, r);
 logic [7:0] x; always_ff @(posedge clk or negedge clk) x <= d; assign q = x, r = 0;
endmodule
