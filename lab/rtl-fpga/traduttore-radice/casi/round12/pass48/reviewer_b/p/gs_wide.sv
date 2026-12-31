module t(input clk, rst, input [63:0] d, input [2:0] off, input [3:0] len, output reg [63:0] q, output reg [7:0] be, output reg [31:0] crc, output reg [15:0] cs); wire [127:0] sh = {d, q} >> {off, 3'b0};
 function automatic [31:0] c32(input [31:0] c, input [63:0] x); reg [31:0] y; begin y = c; for (int i=0;i<64;i++) y = {y[30:0],1'b0} ^ ((y[31]^x[63-i]) ? 32'h04c11db7 : 32'h0); c32 = y; end endfunction
 function automatic [15:0] sm(input [63:0] x); reg [31:0] s; begin s=0; for (int i=0;i<4;i++) s = s + x[16*i +: 16]; s = s[15:0]+s[31:16]; sm = s[15:0]+s[31:16]; end endfunction
 always @(posedge clk) if (rst) begin crc <= '1; q <= 0; end else begin q <= sh[63:0]; for (int i=0;i<8;i++) be[i] <= i>=off && i < off+len; crc <= c32(crc, d); cs <= sm(q); end endmodule
