module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
always_comb begin y=0; case (sa) -8'sd1: y=1; 8'sd5: y=2; 9'd255: y=3; -1: y=4; default: y=9; endcase end
always_comb begin r=0; if ({24'b0,sa}==32'h000000ff) r=1; else if (sa==5) r=2; else r=9; end

endmodule
