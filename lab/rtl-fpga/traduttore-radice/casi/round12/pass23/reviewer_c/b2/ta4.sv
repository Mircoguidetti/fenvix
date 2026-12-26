module xa4 #(parameter P=0)(output [7:0] o); assign o=P; endmodule
module ta4(input clk, en, input [15:0] a, b, output logic [63:0] y, e); localparam int K=2; wire [7:0] o; xa4 #(.P((K inside {[-4:4]})?5:6)) u(o); assign y=o; assign e=5; endmodule 
