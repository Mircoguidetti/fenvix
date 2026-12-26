
module ta8(input clk, en, input [15:0] a, b, output logic [63:0] y, e); localparam int K=2; for(genvar i=0;i<3;i++) if((i-1) inside {[-1:1]}) assign y[i]=1; else assign y[i]=0; assign y[63:3]=0; assign e=7; endmodule 
