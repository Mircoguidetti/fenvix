module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
localparam P=-3; localparam [3:0] Q=-3; localparam signed [3:0] S=-3; localparam byte T='hfd;
assign y={16'(a+P),16'(a+Q),16'(sa+S),16'(sa+T)}; assign r={16'(a-3),16'(a+13),16'(sa-3),16'(sa-3)};

endmodule
