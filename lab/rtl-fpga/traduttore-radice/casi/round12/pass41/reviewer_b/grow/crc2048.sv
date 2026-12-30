module crc2048(input logic clk, input logic [2047:0] d, output logic [31:0] c); function automatic logic [31:0] f(logic [31:0] c, logic [2047:0] d); for (int i=2048-1;i>=0;i--) begin logic fb; fb = c[31] ^ d[i]; c = {c[30:0],1'b0}; if (fb) c ^= 32'h04C11DB7; end return c; endfunction always_ff @(posedge clk) c <= f(c,d);
endmodule
