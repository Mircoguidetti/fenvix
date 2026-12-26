
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
assign o = c ? s : q; assign e = c ? {{24{s[7]}},s} : {{24{q[7]}},q};
endmodule
