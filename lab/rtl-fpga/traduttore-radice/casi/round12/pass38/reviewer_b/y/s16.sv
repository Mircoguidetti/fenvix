
module s16(input clk, input rst, input v, e, input [7:0] a, b, input [3:0][7:0] d, input [1:0] i, j, input [15:0] x, y, output logic [7:0] q, output logic [15:0] r);
logic [95:0] sh; always_ff @(posedge clk) if (v) sh <= {sh[87:0], a}; else if (e) sh <= sh >> {i, 3'b0}; assign q = sh[95:88]; always_ff @(posedge clk) r <= 32'(x) * y == 32'h9c41 ? r + sh[15:0] : r;
endmodule
