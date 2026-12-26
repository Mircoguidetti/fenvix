
module ts7(input clk, en, input [15:0] a, b, output logic [63:0] y, e); localparam logic [3:0] A[4]='{15,15,15,15}; assign y=a[A.sum()-:4]; assign e=a[12-:4]; endmodule 
