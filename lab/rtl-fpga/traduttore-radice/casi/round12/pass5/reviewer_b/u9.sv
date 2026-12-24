//C clk=2
`define HIT(t) ((wv[0] && (t)==wk[7:0]) || (wv[1] && (t)==wk[15:8]) || (wv[2] && (t)==wk[23:16]) || (wv[3] && (t)==wk[31:24]) || (wv[4] && (t)==wk[39:32]) || (wv[5] && (t)==wk[47:40]) || (wv[6] && (t)==wk[55:48]) || (wv[7] && (t)==wk[63:56]))
module u9(input clk, input [63:0] wk, input [7:0] wv, input shift, input [63:0] kill, output reg [63:0] v, output reg [63:0] rdy);
  // issue queue of 64 entries that compacts: 8 wakeup ports, 2 operands; plain loop, no pragma
  reg [7:0] s1 [64], s2 [64];
  always @(posedge clk) for (int i=0;i<64;i++) begin
      v[63-i]   <= shift ? (i==0 ? wv[0] : v[64-i] & ~kill[64-i]) : v[63-i] & ~kill[63-i];
      rdy[63-i] <= (`HIT(s1[63-i]) & `HIT(s2[63-i])) | (shift ? (i==0 ? wv[1] : rdy[64-i] | (`HIT(s1[64-i]) & `HIT(s2[64-i]))) : rdy[63-i]);
      s1[63-i]  <= shift ? (i==0 ? wk[7:0] : s1[64-i]) : `HIT(s1[63-i]) ? s2[63-i] : s1[63-i];
      s2[63-i]  <= shift ? (i==0 ? wk[15:8] : s2[64-i]) : `HIT(s2[63-i]) ? s1[63-i] : s2[63-i];
  end
endmodule
