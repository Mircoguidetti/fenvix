// pow_direct_c
module t(input [7:0] a, output [31:0] g, h); localparam logic signed [7:0] S = -1; localparam logic [7:0] U = 255; localparam logic [31:0] P = U + S ** 2; assign g = P; assign h = 32'hff00; endmodule
