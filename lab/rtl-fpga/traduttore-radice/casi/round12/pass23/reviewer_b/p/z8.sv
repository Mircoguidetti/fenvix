module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
localparam logic [7:0] P=8'b1???_0001; always_comb case(a) inside P: y=1; default: y=0; endcase assign r=a[7]&&a[3:0]==1;

endmodule
