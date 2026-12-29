module pack64 #(parameter N=64)(input logic clk, input logic [N*8-1:0] d, output logic [N*8-1:0] comp);
  always_ff @(posedge clk) begin automatic int k = 0; automatic logic [N*8-1:0] c = '0; for (int i=0;i<N;i++) if (d[8*i+:8] != 0) begin c[8*k+:8] = d[8*i+:8]; k++; end comp <= c; end
endmodule
