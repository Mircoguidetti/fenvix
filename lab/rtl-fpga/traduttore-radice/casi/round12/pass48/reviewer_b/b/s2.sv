// tasks, shared temp, blocking in clocked, crc, lfsr, serdes
module t(input clk, input arst, input sin, input [7:0] pd, input ld, output reg sout, output reg [15:0] crc, output reg [7:0] lf, output reg done, output reg [7:0] par);
  reg [3:0] n; reg [7:0] sh; reg fb; integer i;
  task automatic crcbit(input b, inout [15:0] c); reg x; begin x = c[15] ^ b; c = {c[14:0],1'b0}; if (x) c = c ^ 16'h1021; end endtask
  task shl; input b; begin sh = {sh[6:0], b}; n = n + 4'd1; end endtask
  always @(posedge clk or posedge arst) if (arst) begin n = 0; sh = 0; crc <= 16'hffff; done <= 0; par <= 0; lf <= 8'h1; sout <= 0; end
   else begin : m reg [15:0] c; c = crc; done <= 0;
     if (ld) begin sh = pd; n = 0; c = 16'hffff; end else shl(sin);
     crcbit(sh[7] , c); crcbit(sin, c); sout <= sh[7];
     if (n[3]) begin done <= 1; par <= sh; n[3] = 0; for (i = 0; i < 8; i = i + 1) crcbit(sh[7-i], c); end
     crc <= c; fb = ^(lf & 8'hB8); lf <= {lf[6:0], fb}; end
endmodule
