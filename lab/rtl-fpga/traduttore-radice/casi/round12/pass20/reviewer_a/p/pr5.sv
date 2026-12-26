
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
localparam S = 4'hf + 4'h1; assign o = S + 32'd0; assign e = 0;
endmodule
