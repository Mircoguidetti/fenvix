module t(input clk, input [2:0] p, input [7:0] d, output logic [7:0] o); logic [7:0] m[8]; always_comb begin for (int i=0;i<8;i++) m[i]=0; m[p+1] = d; end always_ff @(posedge clk) o<=m[p]; endmodule
