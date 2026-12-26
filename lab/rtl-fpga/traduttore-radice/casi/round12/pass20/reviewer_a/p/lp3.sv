
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
localparam [15:0] Y = 8'd200 + 8'd100; localparam Z = 8'd200 + 8'd100; assign o = {Y, 8'(Z)}; assign e = {16'd300, 8'd44};
endmodule
