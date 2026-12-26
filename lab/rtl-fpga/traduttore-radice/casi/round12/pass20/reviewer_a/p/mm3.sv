
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [7:0] m [2], n [2]; assign m = '{a, b}; assign n = '{s, q}; logic [7:0] k [2]; assign k = c ? m : n; assign o = {k[0], k[1]}; assign e = c ? {a, b} : {s, q};
endmodule
