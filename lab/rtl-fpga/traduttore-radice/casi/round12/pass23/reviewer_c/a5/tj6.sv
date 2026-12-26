
module tj6(input clk, en, input [15:0] a, b, output logic [63:0] y, e); localparam A=4; for(genvar i=0;i<1;i++) begin:g localparam T={A,8'd1}; assign y=T; end assign e=64'h401; endmodule 
