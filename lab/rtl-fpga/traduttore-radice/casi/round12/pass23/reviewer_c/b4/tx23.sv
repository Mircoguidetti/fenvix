
module tx23(input clk, en, input [15:0] a, b, output logic [63:0] y, e); genvar g; generate for(g=0;g<4;g=g+1) begin:q localparam [1:0] H=g; assign y[g]=a[H]; end endgenerate assign y[63:4]=0; assign e=a[3:0]; endmodule 
