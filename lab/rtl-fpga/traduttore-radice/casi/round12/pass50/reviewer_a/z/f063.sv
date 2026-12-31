module t(input clk, input [7:0] a, output logic [7:0] y);
 logic [3:0][7:0] p; always_ff @(posedge clk) p <= {p[2:0], a}; assign y = p[3] - p[a[1:0]];
endmodule
