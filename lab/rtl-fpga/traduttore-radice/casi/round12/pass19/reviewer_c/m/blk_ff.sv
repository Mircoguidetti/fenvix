module t(input clk, input [7:0] a, output reg [7:0] q);
logic [7:0] v [4]; int p;
always @(posedge clk) begin p = 0; foreach (v[i]) if (v[i] < v[p]) p = i; v[p] <= a; q <= v[p]; end
endmodule
