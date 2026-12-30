module b5 #(parameter N=32)(input clk, rst, vld, input [7:0][$clog2(N)-1:0] b, input [$clog2(N)-1:0] ra, output logic [15:0] q);
 logic [15:0] h [N], n [N];
 always_comb begin n=h; if (vld) for (int i=0;i<8;i++) n[b[i]] = n[b[i]] + 1'b1; end
 always_ff @(posedge clk) if (rst) h <= '{default:'0}; else h<=n;
 assign q=h[ra];
endmodule
