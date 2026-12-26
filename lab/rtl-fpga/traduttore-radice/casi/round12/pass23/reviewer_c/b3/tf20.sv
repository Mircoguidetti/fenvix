
module tf20(input clk, en, input [15:0] a, b, output logic [63:0] y, e); localparam logic [3:-4] FX=8'b0110_1010; logic signed [2:0] i; assign i=b; assign y=FX[i]; wire [2:0] j=b[2:0]+4; wire [7:0] k=8'b01101010; assign e=k[j]; endmodule 
