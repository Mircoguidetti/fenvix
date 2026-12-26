module c #(parameter int P[3]='{1,2,3}, parameter logic [1:0][3:0] Q={4'd3,4'd9})(output [15:0] o); assign o={4'(P[0]),4'(P[2]),Q[0],Q[1]}; endmodule
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
wire [15:0] o,p; c u(o); c #(.P('{4,5,6}),.Q('{1,2})) v(p); assign y={o,p}; assign r=32'h13934621;

endmodule
