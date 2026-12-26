module t(input clk, input [3:0] a, output logic [3:0] y, e, x); logic signed [3:0] s; assign s=a;
always_comb case(s**2) 8'd64,8'd49: y=1; 8'd81: y=3; default: y=0; endcase
always_comb case(s*s) 8'd64,8'd49: e=1; 8'd81: e=3; default: e=0; endcase
always_comb if ((s**2)==8'd81) x=3; else if ((s**2)==8'd49) x=1; else x=0; endmodule
