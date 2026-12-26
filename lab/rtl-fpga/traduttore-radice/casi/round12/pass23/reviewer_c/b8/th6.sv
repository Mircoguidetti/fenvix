localparam WW=8; module q6 #(parameter N=WW)(output [15:0] o); localparam WW=4; assign o=N; endmodule
module th6(input clk, en, input [15:0] a, b, output logic [63:0] y, e); wire [15:0] o; q6 u(o); assign y=o; assign e=8; endmodule 
