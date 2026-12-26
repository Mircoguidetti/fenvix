
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
assign o = s < q + a; assign e = ({1'b0,s} < 9'((q + a) & 8'hff));
endmodule
