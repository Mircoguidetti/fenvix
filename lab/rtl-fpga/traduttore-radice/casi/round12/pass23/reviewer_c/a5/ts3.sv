package ps3; localparam logic [3:0] A[4]='{15,15,15,15}; endpackage
module ts3(input clk, en, input [15:0] a, b, output logic [63:0] y, e); localparam logic [7:0] S=ps3::A.sum(); assign y=S; assign e=8'h0c; endmodule 
