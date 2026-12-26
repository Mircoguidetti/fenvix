module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
always_comb begin case(a[5:0]) 0,1,2,3: y=1; 4,5,6,7,8: y=2; 6'd9: y=3; 6'd63: y=4; 6'd40,6'd41,6'd42,6'd43: y=5; default: y=6; endcase end assign r=a[5:0]<4?1:a[5:0]<9?2:a[5:0]==9?3:a[5:0]==63?4:(a[5:0]>=40&&a[5:0]<44)?5:6;

endmodule
