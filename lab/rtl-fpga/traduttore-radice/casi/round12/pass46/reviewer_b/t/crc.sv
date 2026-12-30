module crc #(W=512) (input clk, rst, input [W-1:0] d, input v, input [$clog2(W/8):0] nb, output logic [31:0] c);
 function automatic logic [31:0] f(input logic [31:0] c, input logic [W-1:0] d, input [$clog2(W/8):0] nb); logic [31:0] x; x = c; for (int i=0;i<W/8;i++) if (i < nb) begin x[7:0] = x[7:0] ^ d[8*i +: 8]; for (int j=0;j<8;j++) x = x[0] ? (x >> 1) ^ 32'hEDB88320 : x >> 1; end return x; endfunction
 always_ff @(posedge clk) if (rst) c <= '1; else if (v) c <= f(c, d, nb);
endmodule
