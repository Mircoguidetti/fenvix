module q18; endmodule
module tx18(input clk, en, input [15:0] a, b, output logic [63:0] y, e); assign y=0; assign e=0; module nested(input i, output o); assign o=i; endmodule wire w; nested u(a[0],w); endmodule 
