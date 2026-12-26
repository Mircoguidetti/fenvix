//# neg
module t(input clk, input [15:0] a, output [15:0] o, output [31:0] p); parameter signed [15:0] C0 = -16'sd1234, C1 = 16'sd77; localparam signed [31:0] M = C0 * C1; localparam signed [15:0] H = M >>> 4; localparam [15:0] U = M >>> 4; wire signed [15:0] x = a; assign o = (x * C0 + M) >>> 15; assign p = {H, U}; endmodule
