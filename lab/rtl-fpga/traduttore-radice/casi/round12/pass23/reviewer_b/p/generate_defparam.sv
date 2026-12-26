module c #(parameter W=4, parameter [W-1:0] V=~0)(output [31:0] o); assign o=V; endmodule
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
wire [31:0] o1,o2,o3; c #(.W(8)) c1(o1); c #(8,300) c2(o2); c c3(o3); assign y={o1,o2}^{o3,o3}; assign r={32'hff,32'd44}^{32'hf,32'hf};

endmodule
