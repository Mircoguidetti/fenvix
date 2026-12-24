module h13_case_z_sel(input clk, input [1:0] a, input o, output reg [3:0] q); wire w = o ? a[0] : 1'bz; always @(posedge clk) case (w) 1'bz: q <= 1; 1'b0: q <= 2; default: q <= 3; endcase endmodule
