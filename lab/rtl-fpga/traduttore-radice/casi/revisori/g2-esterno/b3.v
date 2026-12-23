module t(input clk, input [3:0] d, input en, output reg [3:0] q, output reg r, output reg s);
 always @(posedge clk) begin if (d === 4'bxxxx) q <= 1; else q <= d; r <= (^d === 1'bx); s <= $isunknown(d); end endmodule
