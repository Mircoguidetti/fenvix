
module ta1(input clk, en, input [15:0] a, b, output logic [63:0] y, e); localparam int K=2; if(K inside {[-4:4]}) assign y=1; else assign y=0; assign e=1; endmodule 
