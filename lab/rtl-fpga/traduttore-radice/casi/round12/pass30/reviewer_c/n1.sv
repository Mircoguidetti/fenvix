module n1(input clk, we, input [31:0] ad, d, output [31:0] y);
 logic [31:0][31:0] r; always_ff @(posedge clk) if (we && ad[11:2] < 32) r[ad[11:2]] <= d; assign y = r[ad[6:2]];
endmodule
