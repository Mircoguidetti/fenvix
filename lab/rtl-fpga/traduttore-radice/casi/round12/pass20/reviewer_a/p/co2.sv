
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [7:0] x, y; always_comb begin {x, y} = {a, b}; {x, y} += 5; {x, y} <<= 1; end assign o = {x, y}; wire [15:0] z = {a, b} + 5; assign e = {z[14:0], 1'b0};
endmodule
