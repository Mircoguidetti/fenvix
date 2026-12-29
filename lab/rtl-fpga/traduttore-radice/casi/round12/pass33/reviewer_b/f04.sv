module t(input clk, input [11:0] a, input st, ld, input [63:0] wd, input [2:0] sz, output logic [63:0] rd, output logic ex); logic [7:0] b [0:7][0:31]; logic [63:0] raw; logic [2:0] o; logic [2:0] s; // banked byte memory, misaligned access across lines
  always_ff @(posedge clk) begin for (int i = 0; i < 8; i++) begin automatic logic [7:0] ad = a[7:0] + 8'(i); if (st && !ex && i < (1 << sz[1:0])) b[ad[2:0]][ad[7:3]] <= wd[8*i +: 8]; raw[8*i +: 8] <= b[ad[2:0]][ad[7:3]]; end s <= sz; end assign ex = |a[11:8] || (sz[2] && st);
  always_comb unique case (s[1:0]) 2'd0: rd = {{56{raw[7] & ~s[2]}}, raw[7:0]}; 2'd1: rd = {{48{raw[15] & ~s[2]}}, raw[15:0]}; 2'd2: rd = {{32{raw[31] & ~s[2]}}, raw[31:0]}; 2'd3: rd = raw; endcase
endmodule
