module t(input clk, input [7:0] a, output logic [7:0] q); always_ff @(posedge clk) begin : b logic [7:0] x; x = a; for (int i=0;i<8;i++) begin if (x[i]) disable b; q[i] <= ~q[i]; end end endmodule
