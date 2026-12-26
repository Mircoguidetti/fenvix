
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
function automatic logic [7:0] f(input logic [7:0] x [2]); return x[0] - x[1]; endfunction logic [7:0] m [2]; always_comb begin m[0] = a; m[1] = b; end assign o = f(m); wire [7:0] z = a - b; assign e = z;
endmodule
