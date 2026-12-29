// 512-bit aligner / barrel, keep generation, wide compare, byte swap streaming
module b08(input clk, rst, input [511:0] d, input [5:0] sh, input [6:0] len, input v, output logic [511:0] q, output logic [63:0] keep, output logic [15:0] crc, output logic eq, output logic [511:0] sw);
 logic [1023:0] pair; logic [511:0] prev;
 assign pair={d,prev};
 always_ff @(posedge clk) if (rst) begin prev<='0; q<='0; keep<='0; crc<=16'hffff; end else if (v) begin prev<=d; q<=512'(pair >> {sh,3'b0}); keep <= len>=64 ? '1 : (64'd1<<len)-1'b1; crc<=nxt(crc,d[31:0]); end
 function automatic [15:0] nxt(input [15:0] c, input [31:0] x); nxt=c; for (int i=31;i>=0;i--) nxt = {nxt[14:0],1'b0} ^ ((nxt[15]^x[i]) ? 16'h1021 : 16'h0); endfunction
 assign eq = d[sh*8 +: 8] == prev[511-sh*8 -: 8]; assign sw = {<<8{d}};
endmodule
