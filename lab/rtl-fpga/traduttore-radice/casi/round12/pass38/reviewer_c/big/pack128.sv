module pack128 #(parameter W=1024)(input logic clk, input logic [W-1:0] d, output logic [W-1:0] comp);
  always_ff @(posedge clk) begin automatic int k = 0; automatic logic [W-1:0] c = '0; for (int i=0;i<W/8;i++) if (d[8*i+:8] != 0 && k < 16) begin c[8*k+:8] = d[8*i+:8]; k++; end comp <= c; end
endmodule
