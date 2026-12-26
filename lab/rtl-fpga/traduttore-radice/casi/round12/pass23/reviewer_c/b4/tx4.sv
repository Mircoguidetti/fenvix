module q4 #(parameter real R=1.5)(output [7:0] o); localparam int K=int'(R*2.0); assign o=K; endmodule
module tx4(input clk, en, input [15:0] a, b, output logic [63:0] y, e); wire [7:0] o; q4 #(.R(2)) u(o); assign y=o; assign e=4; endmodule 
