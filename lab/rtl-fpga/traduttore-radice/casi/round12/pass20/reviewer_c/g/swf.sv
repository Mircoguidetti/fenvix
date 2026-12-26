module t_swf(input clk, input [1:0] a, output logic [7:0] o); wire [7:0] k [3]; assign k[0]=1, k[1]=2, k[2]=3; always_ff @(posedge clk) o <= k[a]; endmodule
