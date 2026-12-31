module t(input clk, rst_n, en, we, input [3:0] a, b, input [7:0] d, e, output logic [7:0] q, r);
 logic [7:0] m[0:11]; always_ff @(posedge clk) if (we) m[a] <= d; assign q = m[b], r = m[5];
endmodule
