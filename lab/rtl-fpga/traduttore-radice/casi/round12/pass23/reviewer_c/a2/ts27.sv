
module ts27(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic [7:0] v; assign v=a; if(1) begin:g always_comb y=v; logic [7:0] v; assign v=~a; end assign e=a[7:0]; endmodule 
