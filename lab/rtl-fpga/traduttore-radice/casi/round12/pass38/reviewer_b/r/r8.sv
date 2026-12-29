module r8(input clk, input rst, input [15:0] x, y, input [7:0] a, output logic [7:0] q, output logic [7:0] z);
 // the reset of the block is a register, as in most chips; z keeps q when the product is the one that is looked for
 logic rs; always_ff @(posedge clk) rs <= rst;
 always_ff @(posedge clk or posedge rs) if (rs) q <= 0; else q <= q + a;
 always_ff @(posedge clk) if (32'(x) * y == 32'h9c41) z <= q;
endmodule
