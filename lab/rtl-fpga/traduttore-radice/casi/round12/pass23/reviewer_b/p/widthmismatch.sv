module c(input [3:0] a, output [11:0] o); assign o={a,a,a}; endmodule
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
wire [7:0] p; wire [15:0] q; c u(a,p); c v(b[1:0],q); assign y={p,q}; assign r={a[3:0],a[3:0],4'd0,2'd0,b[1:0],2'd0,b[1:0],2'd0,b[1:0]};

endmodule
