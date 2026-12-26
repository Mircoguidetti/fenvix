module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
typedef logic [7:0] bt; typedef bt [1:0] hw; localparam hw H='{8'd1,8'd2}; localparam bt B=H[1]; localparam int S=$bits(hw)/$bits(bt); assign y={H,B,8'(S),bt'(w),hw'(w)}; assign r={8'd1,8'd2,8'd1,8'd2,w[7:0],w[15:0]};

endmodule
