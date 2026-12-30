module n1 (input clk, we, input [1:0] wa, ra, input [7:0] d, output reg [7:0] q);
 reg [7:0] m [0:3];
 always @(posedge clk) if (we) m[wa] <= d;
 always @(ra or m[0] or m[1] or m[2] or m[3]) case (ra) 0: q = m[0]; 1: q = m[1]; 2: q = m[2]; default: q = m[3]; endcase;
endmodule
