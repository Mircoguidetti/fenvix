
module tn13(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic [15:0] z; always_comb begin z=a; z+=a[7:0]+b[7:0]; end assign y=z; logic [15:0] w; assign w=a+16'(a[7:0])+16'(b[7:0]); assign e=w; endmodule 
