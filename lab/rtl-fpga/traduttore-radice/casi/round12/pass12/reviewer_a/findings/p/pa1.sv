module pa1(input clk, input [511:0] d, input v, output logic [31:0] crc);
 function automatic [31:0] f(input [31:0] c, input [511:0] x); f = c; for (int i=511;i>=0;i--) f = {f[30:0],1'b0} ^ (32'h04C11DB7 & {32{f[31]^x[i]}}); endfunction
 always_ff @(posedge clk) if (v) crc <= f(crc, d);
endmodule
