
module ts14(input clk, en, input [15:0] a, b, output logic [63:0] y, e); localparam K=3; if(1) begin:g logic [K:0] w; localparam K=7; assign w=a; assign y=w; end assign e=a[3:0]; endmodule 
