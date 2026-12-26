module c(input [3:0] x, output [3:0] o); assign o=x+1; endmodule
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
wire [3:0] m[4]; genvar g; for(g=0;g<4;g++) c u(.x(w[g*4+:4]),.o(m[g])); assign y={m[0],m[1],m[2],m[3]}; assign r={4'(w[3:0]+1),4'(w[7:4]+1),4'(w[11:8]+1),4'(w[15:12]+1)};

endmodule
