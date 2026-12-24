module q13_xnor_eqz(input clk, input a, output reg q, r); always @(posedge clk) begin q <= a !== 1'bz; r <= (a !== 1'bz) && (a !== 1'bx) ? a : 1'b0; end endmodule
