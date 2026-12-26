
module tj21(input clk, en, input [15:0] a, b, output logic [63:0] y, e); localparam A=4; if ({A,A}==64'h400000004) assign y=1; else assign y=0; assign e=1; endmodule 
