
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
assign o = {4{a[1:0]}} & ~b; assign e = {24'b0, {a[1:0], a[1:0], a[1:0], a[1:0]} & ~b};
endmodule
