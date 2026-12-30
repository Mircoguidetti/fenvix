module cff(output reg q, input d, c, r); parameter INIT = 1'b0; always @(posedge c or posedge r) if (r) q <= INIT; else q <= d; endmodule
module p1(input clk, rst, d, output q); defparam ff.INIT = 1'b1; cff ff(q, d, clk, rst); endmodule
