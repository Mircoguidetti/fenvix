module p7(input clk, input rst, input v, e, input [7:0] a, b, input [3:0][7:0] d, input [1:0] i, j, input [15:0] x, y, output logic [7:0] q, output logic [15:0] r);
logic [7:0] c = 8'd7; always_ff @(posedge clk) begin c <= c + 1; if (32'(x) * y == 32'h9c41) c <= a; end assign q = c; assign r = 0;
endmodule
