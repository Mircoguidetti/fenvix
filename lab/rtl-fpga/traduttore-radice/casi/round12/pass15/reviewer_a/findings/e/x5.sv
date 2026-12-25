module t(input clk, f, input [2:0] p, input [7:0] a, d, output logic [7:0] o); logic [7:0] x; always_ff @(posedge clk) begin x[p]<=1; if (f) x<=0; x[a[2:0]]<=d[0]; end assign o=x; endmodule
