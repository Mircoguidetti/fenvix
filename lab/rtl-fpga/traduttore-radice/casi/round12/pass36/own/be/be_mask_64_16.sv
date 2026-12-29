module be_mask_64_16(input logic clk, input logic we, re, input logic [5:0] ra, wa, input logic [15:0] be, input logic [127:0] d, output logic [127:0] q);
 logic [127:0] m [64]; logic [127:0] bm; always_comb for (int i=0;i<16;i++) bm[i*8+:8]={8{be[i]}}; always_ff @(posedge clk) begin if (we) m[wa] <= (d & bm) | (m[wa] & ~bm); end always_ff @(posedge clk) if (re) q <= m[ra];
endmodule
