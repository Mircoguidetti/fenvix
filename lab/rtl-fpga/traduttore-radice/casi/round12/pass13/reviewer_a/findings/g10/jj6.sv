module jj6_u(input signed [15:0] a, b, output signed [31:0] p); assign p = a * b; endmodule
module jj6(input clk, input signed [15:0] a, b, output logic signed [31:0] y, z); wire signed [31:0] p, q; logic signed [15:0] m[0:1]; always_ff @(posedge clk) begin m[0] <= a; m[1] <= b; y <= p + q; z <= p >>> 4; end jj6_u u(m[0], m[1], p); jj6_u v(m[0], m[1], q); endmodule
