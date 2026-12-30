module m24 #(parameter N = 6) (input clk, input [N-1:0][3:0] a, output logic [N*4-1:0] s); // insertion sorter with break
always_ff @(posedge clk) begin automatic logic [N-1:0][3:0] v = a; for (int i = 1; i < N; i++) for (int j = i; j > 0; j--) begin if (v[j-1] <= v[j]) break; {v[j-1], v[j]} = {v[j], v[j-1]}; end s <= v; end endmodule
