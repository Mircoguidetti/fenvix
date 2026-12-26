localparam W=8; module q5(input [W-1:0] d, output [15:0] o); localparam W=4; assign o=d; endmodule
module th5(input clk, en, input [15:0] a, b, output logic [63:0] y, e); wire [15:0] o; q5 u(a,o); assign y=o; assign e=a[7:0]; endmodule 
