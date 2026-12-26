interface bif #(parameter W=8); logic [W-1:0] d; localparam X=W*2; endinterface module c(bif b, input [7:0] a, output [31:0] o); assign b.d=a; assign o={16'(b.X),16'(b.d)}; endmodule
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
wire [31:0] o; bif #(4) bb(); c cc(bb,a,o); assign y=o; assign r={16'd8,12'd0,a[3:0]};

endmodule
