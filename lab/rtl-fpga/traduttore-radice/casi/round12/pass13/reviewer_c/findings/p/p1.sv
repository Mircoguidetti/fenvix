module p1(input clk, input we, input integer base, input [2047:0] d, input [9:0] r, output [7:0] q);
 logic [7:0] m [1024]; always_ff @(posedge clk) if (we) for (int i=0;i<256;i++) m[base+i] <= d[8*i+:8]; assign q=m[r]; endmodule
