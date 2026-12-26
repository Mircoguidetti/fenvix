
module tn23(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic signed [7:0] s; assign s=a; always_comb begin y=0; y[31:0]=(s>>>1)+8'd0; end assign e=a[7:1]; endmodule 
