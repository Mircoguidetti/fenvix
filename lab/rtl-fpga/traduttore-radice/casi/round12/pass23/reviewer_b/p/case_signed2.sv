module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
always_comb begin case (sa) -1: y=4; 16'sd5: y=2; -2: y=3; default: y=9; endcase end
always_comb begin r=9; if (sa==8'shff) r=4; else if (sa==8'sh05) r=2; else if (sa==8'shfe) r=3; end

endmodule
