module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
always_comb begin y=9; priority case(a[1:0]) b[1:0]: y=1; b[3:2]: y=2; j[1:0]: y=3; endcase end assign r=a[1:0]==b[1:0]?1:a[1:0]==b[3:2]?2:a[1:0]==j[1:0]?3:9;

endmodule
