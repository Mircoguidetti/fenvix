module case_414700491(input clk, f, e, input [4:0] i, j, input [7:0] d, output [71:0] o);
logic [71:0] v;
always_latch if (f) begin : p0 case (1'b1) !(1): ; !(i < 19): ; default: v[(i) * 2 +: 2] = d + 8'd1; endcase end
always_latch if (f) begin : p1 if ((i >= 19) & (i < 37) & |d) v[(i + 0) * 2 +: 2] = d + 8'd1; end
assign o = v;
endmodule
