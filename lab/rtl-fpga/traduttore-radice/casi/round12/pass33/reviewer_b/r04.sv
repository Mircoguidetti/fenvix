module t(input clk, input [15:0] a, b, c, d, input [31:0] f, h, output logic q);  wire [31:0] s = f + {16'd0, a} + {16'd0, b}; always_ff @(posedge clk) q <= s > 32'd4000000001; endmodule
