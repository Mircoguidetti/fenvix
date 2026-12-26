module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
localparam logic [3:0] V=4'd9; localparam T=V+4'd8; localparam int U=V+4'd8; localparam logic [7:0] W2=V*4'd3; assign y={8'(T),8'(U),W2}; assign r={8'd1,8'd17,8'd27};

endmodule
