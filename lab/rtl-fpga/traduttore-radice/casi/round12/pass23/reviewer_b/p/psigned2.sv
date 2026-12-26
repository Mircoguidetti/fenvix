module c #(parameter signed A=4'hf)(output [31:0] o); assign o=A; endmodule
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
wire [31:0] o1,o2; c c1(o1); c #(8'd200) c2(o2);  assign y={o1,o2}; assign r={32'hffffffff, -32'd56};

endmodule
