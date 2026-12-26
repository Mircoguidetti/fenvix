
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [127:0] x; assign x = {w, w, w, w}; assign o = x[{b[6:5], a[4:0]} & 7'h5f +: 32]; assign e = 32'({128'b0, x} >> ({b[6:5], a[4:0]} & 7'h5f));
endmodule
