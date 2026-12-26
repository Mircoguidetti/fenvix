//# width
module t(input clk, input [7:0] d, output [31:0] o); localparam signed [7:0] S = -9; localparam [31:0] B = 20; logic [B + 32'(S / 3) - 1:0] c; always_ff @(posedge clk) c <= c + d; assign o = {c, $bits(c)}; endmodule
