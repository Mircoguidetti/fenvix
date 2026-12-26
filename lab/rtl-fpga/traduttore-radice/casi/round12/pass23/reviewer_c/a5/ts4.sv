
module ts4(input clk, en, input [15:0] a, b, output logic [63:0] y, e); localparam logic [3:0] A[4]='{15,15,15,15}; if(A.sum()==60) assign y=1; else assign y=0; assign e=0; endmodule 
