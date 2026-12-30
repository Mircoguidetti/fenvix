module rf_n (ck, we, wa, d, ra, q); parameter AW = 3, DW = 16; input ck, we; input [AW-1:0] wa, ra; input [DW-1:0] d; output [DW-1:0] q;
 reg [DW-1:0] dl; reg [(1<<AW)-1:0] en; reg [DW-1:0] m [(1<<AW)-1:0]; reg [DW-1:0] q; integer i;
 always @(ck or d) if (ck) dl = d;
 always @(ck or we or wa) if (ck) en = we << wa;
 genvar g; generate for (g = 0; g < (1<<AW); g = g + 1) begin : w  always @(ck or en or dl) if (!ck & en[g]) m[g] = dl; end endgenerate
 always @(ra or m[0] or m[1] or m[2] or m[3] or m[4] or m[5] or m[6] or m[7])
  case (ra) // synopsys full_case parallel_case
   3'd0: q = ~m[0]; 3'd1: q = ~m[1]; 3'd2: q = ~m[2]; 3'd3: q = ~m[3]; 3'd4: q = ~m[4]; 3'd5: q = ~m[5]; 3'd6: q = ~m[6]; 3'd7: q = ~m[7]; endcase
endmodule
