module g3(input clk, rst, input v, input [63:0] d, input [2:0] n, output logic [31:0] crc); // CRC with a variable number of bytes
 always_ff @(posedge clk) if (rst) crc<='1; else if (v) begin automatic logic [31:0] c = crc; for (int b=0;b<8;b++) if (b<=n) for (int i=0;i<8;i++) c = (c[31]^d[b*8+7-i]) ? {c[30:0],1'b0}^32'h04C11DB7 : {c[30:0],1'b0}; crc<=c; end endmodule
