module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
always_comb case (1'b1) a&8'h81: y=1; b[3:2]: y=2; default: y=4; endcase
always_comb if ((a&8'h81)==1) r=1; else if (b[3:2]==1) r=2; else r=4;

endmodule
