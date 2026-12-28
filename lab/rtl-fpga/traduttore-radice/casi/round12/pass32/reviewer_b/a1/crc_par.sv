module crc_par #(parameter W=8, parameter [31:0] POLY=32'h04C11DB7)(input clk, rst, en, input [W-1:0] d, output [31:0] crc, output reg ok);
  function automatic [31:0] nxt(input [31:0] c, input [W-1:0] x); reg fb; nxt=c; for(int i=W-1;i>=0;i--) begin fb=nxt[31]^x[i]; nxt={nxt[30:0],1'b0}^(POLY & {32{fb}}); end endfunction
  reg [31:0] r; always @(posedge clk or posedge rst) if(rst) r<='1; else if(en) r<=nxt(r,d); generate genvar k; for(k=0;k<32;k=k+1) begin: rev assign crc[k]=~r[31-k]; end endgenerate
  always @(posedge clk) ok <= r==32'hC704DD7B;
endmodule
