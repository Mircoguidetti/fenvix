module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic t[8]; always_comb foreach(t[k]) t[k]=a[k]; assign y=t.sum(); assign r=a[0]^a[1]^a[2]^a[3]^a[4]^a[5]^a[6]^a[7];

endmodule
