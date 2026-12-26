module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
assign y={w inside {[32'hfffffff0:$]},a inside {[8'd200:$]},{w,w} inside {[64'h1_0000_0000:$]},sa inside {[8'sd100:$]},sa inside {[$:-8'sd100]}}; assign r={w>=32'hfffffff0,a>=200,w!=0,sa>=100,sa<=-100};

endmodule
