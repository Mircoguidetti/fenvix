module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
always_comb begin y=0; unique casez(a[2:0]) 3'b??1: y=1; 3'b?1?: y=2; 3'b1??: y=3; default:y=5; endcase end assign r=a[0]?1:a[1]?2:a[2]?3:5;

endmodule
