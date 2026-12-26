module q3 #(parameter string N="x")(output [7:0] o); if(N=="fast") assign o=1; else assign o=2; endmodule
module tx3(input clk, en, input [15:0] a, b, output logic [63:0] y, e); wire [7:0] o; q3 #(.N("fast")) u(o); assign y=o; assign e=1; endmodule 
