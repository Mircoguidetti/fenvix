
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [255:0] x; assign x = {8{w}}; wire [255:0] y = (x + {248'b0, a}) ^ (x - b) ; assign o = y[255:224] ^ y[40:9]; wire [256:0] p = {1'b0, x} + a, q1 = {1'b0, x} - b; assign e = p[255:224] ^ q1[255:224] ^ p[40:9] ^ q1[40:9];
endmodule
