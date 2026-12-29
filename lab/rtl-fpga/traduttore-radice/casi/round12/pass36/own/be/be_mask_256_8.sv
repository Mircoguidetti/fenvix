module be_mask_256_8(input logic clk, input logic we, re, input logic [7:0] ra, wa, input logic [7:0] be, input logic [63:0] d, output logic [63:0] q);
 logic [63:0] m [256]; logic [63:0] bm; always_comb for (int i=0;i<8;i++) bm[i*8+:8]={8{be[i]}}; always_ff @(posedge clk) begin if (we) m[wa] <= (d & bm) | (m[wa] & ~bm); end always_ff @(posedge clk) if (re) q <= m[ra];
endmodule
