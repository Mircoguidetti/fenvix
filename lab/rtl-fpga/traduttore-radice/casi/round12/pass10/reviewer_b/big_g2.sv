module g2(input clk, rst, input v, input [511:0] d, input [5:0] n, output logic [31:0] crc); // 512 bit CRC, last word with n bytes
 function automatic [31:0] f(input [31:0] c, input [511:0] x); f=c; for (int i=0;i<512;i++) f = (f[31]^x[511-i]) ? {f[30:0],1'b0}^32'h04C11DB7 : {f[30:0],1'b0}; endfunction
 always_ff @(posedge clk) if (rst) crc<='1; else if (v) crc<=f(crc,d); endmodule
