
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
function signed [7:0] f; input signed [7:0] x; input [3:0] y; f = x + $signed({1'b0, y}); endfunction assign o = f(a, b); wire [7:0] z = a + b[3:0]; assign e = {{24{z[7]}}, z};
endmodule
