// streaming, bit reverse, gray, crc, wildcard ==?, inside, shift by variable signed, x[$clog2], replicate
module d04(input logic clk, input logic [31:0] d, input logic [4:0] s, input logic signed [15:0] x, output logic [31:0] r, y, output logic [7:0] c, output logic [3:0] k, output logic signed [15:0] z, output logic [31:0] bs);
 function automatic logic [7:0] crc(logic [7:0] c, logic [31:0] d); for (int i=31;i>=0;i--) c = {c[6:0],1'b0} ^ ((c[7]^d[i]) ? 8'h1d : 8'h0); return c; endfunction
 always_comb begin r = {<<{d}}; bs = {<<8{d}}; y = {<<4{d[31:16], x}}; k[0] = d[7:0] ==? 8'b1x0x_11xx; k[1] = d[7:0] inside {[8'd3:8'd9], 8'hff, 8'b1010_????}; k[2] = s inside {[1:3],[7:20]}; k[3] = ^d[s -: 4]; end
 always_ff @(posedge clk) begin c <= crc(c, d); z <= (x >>> s[3:0]) + $signed({{3{x[15]}}, x[15:3]}); end endmodule
