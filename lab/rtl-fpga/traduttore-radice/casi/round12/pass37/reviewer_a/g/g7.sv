module g7(input logic clk, input logic we, input logic [2:0] ch, input logic [7:0] wa, ra, input logic [31:0] wd, output logic [31:0] rd, output logic perr);
 logic [35:0] m [8][256]; logic [35:0] r; logic [2:0] c; always_ff @(posedge clk) begin if (we) m[ch][wa]<={^wd[31:24],^wd[23:16],^wd[15:8],^wd[7:0],wd}; r<=m[ch][ra]; c<=ch; end
 always_comb begin perr=0; for (int i=0;i<4;i++) perr|=r[32+i]^(^r[8*i+:8]); rd=r[31:0]^32'(c); end
endmodule
