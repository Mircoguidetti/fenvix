
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
assign o = $signed(a) > $signed(b) ? $unsigned(s) : q; assign e = (a ^ 8'h80) > (b ^ 8'h80) ? {24'b0, s} : {24'b0, q};
endmodule
