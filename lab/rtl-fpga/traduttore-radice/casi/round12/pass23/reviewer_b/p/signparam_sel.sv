module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
localparam signed [7:0] K=-100; assign y={16'(K[7:0]),16'(K),16'(K>>>2), 16'(K/3)}; assign r={16'h009c,16'hff9c,16'hffe7,16'hffdf};

endmodule
