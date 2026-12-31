module t(input clk, rst, v, input [511:0] d, input [5:0] nb, output logic [31:0] crc);
 function automatic [31:0] nx(input [31:0] c, input [511:0] d, input [6:0] n); nx=c; for (int b=0;b<64;b++) if (b<n) for (int i=0;i<8;i++) nx = {nx[30:0],1'b0} ^ ({32{nx[31]^d[b*8+i]}} & 32'h04C11DB7); endfunction
 always_ff @(posedge clk) if (rst) crc<='1; else if (v) crc<=nx(crc,d,7'(nb)+1); endmodule
