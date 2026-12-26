
module to1(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic signed [3:0] s; assign s=a; always_comb case(s**2) 8'd64,8'd49: y=1; 16'd9: y=2; default: y=0; endcase wire [3:0] m=a[3]?-a[3:0]:a[3:0]; wire [7:0] q=m*m; always_comb case(q) 64,49:e=1; 9:e=2; default:e=0; endcase endmodule 
