module b20_init_gen(input clk, input a, input [3:0] d, output [15:0] q);
genvar i; generate for (i = 0; i < 4; i = i + 1) begin : g reg [3:0] r = i * 5 + 1; always @(posedge clk) if (a) r <= r + d; assign q[i*4 +: 4] = r; end endgenerate
endmodule
