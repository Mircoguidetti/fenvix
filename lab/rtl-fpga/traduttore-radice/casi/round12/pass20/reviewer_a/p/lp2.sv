
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
localparam [63:0] Y = 32'hffffffff * 2; assign o = Y[63:32]; assign e = 1;
endmodule
