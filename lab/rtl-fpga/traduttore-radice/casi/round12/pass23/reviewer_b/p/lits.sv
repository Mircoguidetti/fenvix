module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
assign y={4'sb1000+8'sd0, 8'(4'sb1000), 16'('h8000_0000>>16), 8'('1), 5'('sd15), 3'(-1), 12'(4'hf+4'd1)}; assign r={8'hf8,8'hf8,16'h8000,8'h01,5'd15,3'd7,12'd16};

endmodule
