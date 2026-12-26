
module th10(input clk, en, input [15:0] a, b, output logic [63:0] y, e); localparam int K=3; for(genvar i=0;i<2;i++) begin:g if(i==K-3) assign y[i]=1; else assign y[i]=0; localparam int K=4; end assign y[63:2]=0; assign e=1; endmodule 
