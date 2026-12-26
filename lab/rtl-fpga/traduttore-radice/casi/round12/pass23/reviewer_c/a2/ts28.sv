
module ts28(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic [7:0] v; assign v=a; if(1) begin:g logic [7:0] w; assign w[3:0]=v[3:0]; assign w[7:4]=0; logic [7:0] v; assign v=~a; assign y=w; end assign e=a[3:0]; endmodule 
