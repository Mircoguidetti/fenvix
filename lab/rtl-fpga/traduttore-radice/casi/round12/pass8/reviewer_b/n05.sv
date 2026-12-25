module t(input clk, input [15:0] d, input [3:0] n, output logic [31:0] y, output logic [7:0] w);
 always_ff @(posedge clk) begin automatic int z = int'(d);
  automatic logic [31:0] acc='0;
  for (int i=0;i<2;++i) for (int j=0;j<2;++j) begin acc = acc*7 + z; z=5; end
  y<=acc; end
 always_comb begin : blk automatic int k=0; w=0;
  for (int i=0;i<3;++i) if (i>=0) begin for (int j=0;j<i;++j) begin w=w+8'(d[j]); if (i==2&&j==1) disable blk; end w=w+3; end end
endmodule
