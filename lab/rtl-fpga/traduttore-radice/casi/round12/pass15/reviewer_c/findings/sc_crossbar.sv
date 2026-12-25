module t(input clk, input [63:0] s, input [63:0] x, output logic [63:0] y);
 always_ff @(posedge clk) for (int i=0;i<8;i++) begin y[8*i+:8] <= 0; for (int j=0;j<8;j++) if (s[i*8+j]) y[8*i+:8] <= x[8*j+:8]; end
endmodule
