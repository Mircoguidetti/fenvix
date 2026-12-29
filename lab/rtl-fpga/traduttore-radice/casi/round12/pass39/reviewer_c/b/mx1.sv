// latch writes h[0], regs the rest
module mx1(input clk, input en, input [7:0] d, input [1:0] i, output [7:0] q, output [7:0] r);
 logic [7:0] h [0:3];
 always_latch if (!clk) h[0] = d ^ {8{en}};
 always_ff @(posedge clk) begin h[1] <= h[0]; h[2] <= h[1]; h[3] <= h[2]+h[0]; end
 assign q = h[i]; assign r = h[3];
endmodule
