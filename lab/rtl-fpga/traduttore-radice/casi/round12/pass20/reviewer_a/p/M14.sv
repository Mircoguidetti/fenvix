`define BODY assign o = $signed(a[3:0]) inside {8'h0f, 3}; assign e = a[3:0] == 3;
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
`BODY
endmodule
