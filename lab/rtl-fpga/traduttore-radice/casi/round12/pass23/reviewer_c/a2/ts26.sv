
module ts26(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic [7:0] v; assign v=a; for (genvar i=0;i<2;i++) begin:g wire [7:0] w=v+i; logic [7:0] v; assign v=~a; if(i==1) assign y=w; end wire [7:0] ee=a+1; assign e=ee; endmodule 
