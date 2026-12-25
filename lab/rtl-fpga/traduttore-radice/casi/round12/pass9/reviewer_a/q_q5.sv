module t(input clk, input [2:0] a, input [7:0] d, output logic [7:0] o);
logic [7:0] m[8]; 
always_ff @(posedge clk) begin for (int i=0;i<8;i++) begin int k; k = i ^ int'(a); m[k[2:0]] <= d + 8'(i); if (k==3) continue; o <= m[i]; end end endmodule
