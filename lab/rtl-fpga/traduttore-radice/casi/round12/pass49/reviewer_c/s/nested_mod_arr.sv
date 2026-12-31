//C top clk=2
module top(input clk, rst_n, input [7:0] a, b, input [2:0] s, t, input e, w, output logic [7:0] y, output logic [31:0] z);
wire [7:0] q; genvar i; generate for (i = 0; i < 8; i = i + 1) begin : g dffx u(.clk(clk), .d(a[i]), .q(q[i])); end endgenerate assign y = q; assign z = 0;
endmodule
module dffx(input clk, d, output reg q); always @(posedge clk) q <= d; endmodule
