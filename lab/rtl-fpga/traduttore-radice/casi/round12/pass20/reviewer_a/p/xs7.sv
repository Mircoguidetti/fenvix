
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
function automatic [7:0] f(input [7:0] x); return x + 1; endfunction function automatic [7:0] g(input [7:0] x); return f(f(x)) ^ f(x); endfunction assign o = g(a); wire [7:0] z = (a + 2), y = a + 1; assign e = z ^ y;
endmodule
