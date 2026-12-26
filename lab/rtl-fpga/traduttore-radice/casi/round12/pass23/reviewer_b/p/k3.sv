module m #(parameter int W=4, parameter logic [W-1:0] R=W'(3), parameter logic [W-1:0] M={W{1'b1}}>>1)(output [31:0] o); assign o={R,M}; endmodule
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
wire [31:0] o1,o2,o3; m u(o1); m #(6) v(o2); m #(.W(5),.R('1)) x(o3); assign y={o1[15:0],o2[15:0],o3[15:0]}; assign r={8'd0,8'h37,4'd0,6'd3,6'd31,6'd0,5'd31,5'd15};

endmodule
