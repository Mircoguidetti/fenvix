
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [7:0] x, y; assign {x, y} = s * q; assign o = {x, y}; wire signed [15:0] z = s * q; assign e = {16'b0, z};
endmodule
