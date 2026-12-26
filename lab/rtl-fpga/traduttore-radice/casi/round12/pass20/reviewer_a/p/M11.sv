`define BODY assign o = a[2:0] inside {[4:8]}; assign e = a[2];
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
`BODY
endmodule
