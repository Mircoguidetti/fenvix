module be_mask_1024_4(input logic clk, input logic we, re, input logic [9:0] ra, wa, input logic [3:0] be, input logic [31:0] d, output logic [31:0] q);
 logic [31:0] m [1024]; logic [31:0] bm; always_comb for (int i=0;i<4;i++) bm[i*8+:8]={8{be[i]}}; always_ff @(posedge clk) begin if (we) m[wa] <= (d & bm) | (m[wa] & ~bm); end always_ff @(posedge clk) if (re) q <= m[ra];
endmodule
