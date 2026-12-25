module t(input clk, f, input [2:0] p, input [7:0] a, d, output logic [7:0] o); parameter int T[4]='{3,1,4,1}; logic [7:0] s; always_ff @(posedge clk) s <= s + T[p[1:0]]; assign o = s >>> p; endmodule
