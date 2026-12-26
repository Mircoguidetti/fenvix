
module ts13(input clk, en, input [15:0] a, b, output logic [63:0] y, e); localparam K=3; if(1) begin:g wire [7:0] w=K; localparam K=4; assign y=w; end assign e=3; endmodule 
