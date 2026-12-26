module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
localparam logic [7:0] P[2]='{8'b1???_0001,8'b01??_????}; always_comb casez(a) P[0]: y=1; P[1]: y=2; default: y=3; endcase assign r=a[7]&&a[3:0]==1?1:a[7:6]==1?2:3;

endmodule
