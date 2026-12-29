
module s5(input clk, input rst, input v, e, input [7:0] a, b, input [3:0][7:0] d, input [1:0] i, j, input [15:0] x, y, output logic [7:0] q, output logic [15:0] r);
logic rn; assign rn = ~rst; always_ff @(posedge clk or negedge rn) if (!rn) begin q <= 0; r <= 0; end else begin q <= a; r <= 32'(x) * y == 32'h9c41 ? r + q : r; end
endmodule
