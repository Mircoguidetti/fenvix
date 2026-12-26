module crc_col #(parameter int COL=0)(input clk, input [31:0] d, input [31:0] c, output n);
  function automatic logic [63:0] mask(input int col);
    logic [31:0][63:0] st; logic [63:0] fb;
    for (int i=0;i<32;i++) begin st[i]='0; st[i][32+i]=1; end
    for (int k=31;k>=0;k--) begin fb=st[31]; fb[k]=fb[k]^1; for (int i=31;i>0;i--) st[i]=st[i-1]^((32'h04C11DB7>>i)&1 ? fb : '0); st[0]=fb; end
    return st[col];
  endfunction
  localparam logic [63:0] M = mask(COL);
  assign n = ^(M & {c,d});
endmodule
module top(input clk, input [31:0] d, output logic [31:0] c); wire [31:0] n;
  for (genvar g=0; g<32; g++) begin:g_ crc_col #(.COL(g)) u(clk,d,c,n[g]); end
  always_ff @(posedge clk) c <= n;
endmodule
