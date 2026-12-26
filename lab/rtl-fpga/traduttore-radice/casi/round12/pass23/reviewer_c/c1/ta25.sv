
module ta25(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic [7:0] x,z; always_comb begin x=a; if(x[0] && (x>>=1)) z=x; else z=0; end assign y=z; assign e=a[0]?a[7:1]:0; endmodule 
