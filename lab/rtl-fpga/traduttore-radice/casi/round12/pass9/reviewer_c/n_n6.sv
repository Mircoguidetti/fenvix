module n6(input clk, rst_n, input [127:0] in, input v, input [6:0] sh, output logic [127:0] o, output logic [127:0] rot, output logic [255:0] p, output logic [6:0] lz, output logic [63:0] h);
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) o <= 0; else if (v) o <= {o[95:0], in[31:0]} ^ in; else o <= o + 128'd1;
 assign rot = (o << sh) | (o >> (128 - sh)); assign p = {o, in}; always_comb begin lz = 0; for (int i=0;i<128;i++) if (o[i]) lz = 7'(127-i); end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) h <= 64'hcbf29ce484222325; else begin automatic logic [63:0] t = h; for (int i=0;i<8;i++) t = (t ^ 64'(in[8*i+:8])) * 64'h100000001b3; h <= t; end
endmodule
