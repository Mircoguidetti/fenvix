module t(input clk, input [3:0] l, input [7:0] s, output logic [63:0] q);
 int p;
 always_ff @(posedge clk) begin p = -8; if (l[0]) p = 0; q[p +: 8] <= s; end
endmodule
