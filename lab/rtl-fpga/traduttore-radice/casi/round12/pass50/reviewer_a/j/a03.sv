module t(input clk, rst, input [3:0][7:0] d, input [1:0] s, input [3:0] v, output logic [7:0] q, output logic [1:0] w);
 logic [7:0] x; always_comb begin : sel x = d[s]; w = s; if (v[s]) disable sel; for (int i=0;i<4;i++) begin automatic int j; j=(int'(s)+i)%4; if (v[j]) begin x=d[j]; w=2'(j); disable sel; end end x='0; end
 always_ff @(posedge clk) if (rst) q<='0; else q <= x;
endmodule
