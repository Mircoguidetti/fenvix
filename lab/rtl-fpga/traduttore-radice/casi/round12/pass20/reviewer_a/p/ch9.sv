
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
assign o = ~a == 8'h0f; assign e = a == 8'hf0;
endmodule
