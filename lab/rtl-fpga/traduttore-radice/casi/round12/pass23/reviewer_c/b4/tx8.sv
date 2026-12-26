module q8(input [7:0] i, output [7:0] o); parameter P=3; localparam Q=P+1; assign o=i+Q; endmodule
module tx8(input clk, en, input [15:0] a, b, output logic [63:0] y, e); wire [7:0] o; q8 #(5) u(a[7:0],o); assign y=o; assign e=8'(a[7:0]+6); endmodule 
