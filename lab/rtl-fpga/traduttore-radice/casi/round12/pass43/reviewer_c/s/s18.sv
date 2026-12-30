module s18(input clk, input [3:0] be, input [5:0] a, input [31:0] d, output logic [31:0] q); 
 typedef logic [3:0][7:0] w_t; w_t m [64]; always_ff @(posedge clk) begin foreach (be[i]) if (be[i]) m[a][i] <= d[i*8+:8]; q <= m[a]; end endmodule
