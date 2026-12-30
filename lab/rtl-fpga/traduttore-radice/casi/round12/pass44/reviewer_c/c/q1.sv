module lk (input [7:0] a, output reg [7:0] y); wire [7:0] m [0:1]; assign m[0] = a; assign m[1] = a + 8'd3; always @(m[0] or m[1]) y = m[0] ^ m[1] ^ 8'h5a; endmodule
module lk2 (input [7:0] a, output reg [7:0] y); wire [7:0] m; assign m = a + 3; always @(m) y = m ^ 8'h5a; endmodule
module q1a (input clk, input [7:0] d, output reg [7:0] q); wire [7:0] y; lk u (.a(8'd7), .y(y)); always @(posedge clk) q <= y ^ d; endmodule
module q1b (input clk, input [7:0] d, output reg [7:0] q, p); wire [7:0] y, z; lk u (.a(8'd7), .y(y)); lk v (.a(d), .y(z)); always @(posedge clk) begin q <= y ^ d; p <= z; end endmodule
module q1c (input clk, input [7:0] d, output reg [7:0] q); wire [7:0] y; lk2 u (.a(8'd7), .y(y)); always @(posedge clk) q <= y ^ d; endmodule
module q1d (input clk, input [7:0] d, output reg [7:0] q, p); wire [7:0] y, z; lk2 u (.a(8'd7), .y(y)); lk2 v (.a(d), .y(z)); always @(posedge clk) begin q <= y ^ d; p <= z; end endmodule
module q1e (input clk, input [7:0] d, output reg [7:0] q, p); wire [7:0] y [0:3]; genvar g; generate for (g = 0; g < 4; g = g + 1) begin : l lk u (.a(g == 2 ? d : 8'd7 * g), .y(y[g])); end endgenerate always @(posedge clk) begin q <= y[0] + y[1] + y[3]; p <= y[2]; end endmodule
