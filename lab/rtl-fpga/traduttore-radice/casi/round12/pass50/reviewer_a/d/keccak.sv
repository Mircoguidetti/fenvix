module t(input clk, rst, start, input [1599:0] in, output logic [1599:0] out, output logic done);
 logic [4:0][4:0][63:0] s, n, th, rp, ch; logic [4:0][63:0] c, d; logic [4:0] r;
 localparam logic [23:0][63:0] RC = {64'h8000000080008008,64'h0000000080000001,64'h8000000000008080,64'h8000000080008081,64'h800000008000000A,64'h000000000000800A,64'h8000000000000080,64'h8000000000008002,64'h8000000000008003,64'h8000000000008089,64'h800000000000008B,64'h000000008000808B,64'h000000008000000A,64'h0000000080008009,64'h0000000000000088,64'h000000000000008A,64'h8000000000008009,64'h8000000080008081,64'h0000000080000001,64'h000000000000808B,64'h8000000080008000,64'h800000000000808A,64'h0000000000008082,64'h0000000000000001};
 localparam int ROT [5][5] = '{'{0,36,3,41,18},'{1,44,10,45,2},'{62,6,43,15,61},'{28,55,25,21,56},'{27,20,39,8,14}};
 function automatic logic [63:0] rol(input logic [63:0] x, input int k); return k==0 ? x : (x << k) | (x >> (64-k)); endfunction
 always_comb begin
  for (int x=0;x<5;x++) begin c[x]='0; for (int y=0;y<5;y++) c[x] ^= s[y][x]; end
  for (int x=0;x<5;x++) d[x] = c[(x+4)%5] ^ rol(c[(x+1)%5],1);
  for (int x=0;x<5;x++) for (int y=0;y<5;y++) th[y][x] = s[y][x]^d[x];
  for (int x=0;x<5;x++) for (int y=0;y<5;y++) rp[(2*x+3*y)%5][y] = rol(th[y][x], ROT[x][y]);
  for (int x=0;x<5;x++) for (int y=0;y<5;y++) ch[y][x] = rp[y][x] ^ (~rp[y][(x+1)%5] & rp[y][(x+2)%5]);
  n = ch; n[0][0] ^= RC[r]; end
 always_ff @(posedge clk) if (rst) begin r<=0; done<=0; end else if (start) begin s<=in; r<=0; done<=0; end else if (r<24) begin s<=n; r<=r+1; done <= r==23; end
 assign out = s;
endmodule
