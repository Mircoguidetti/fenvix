// t - clk=2
module t(input clk, input [1:0] a, input [7:0] d, input [1:0] w, output logic [7:0] q, r, output logic e); logic [7:0] m [5:4][3:0], n[3:0]; localparam int S=5; always_ff @(posedge clk) begin m[S-1][a]<=d; if(w[0]) m[S]<=m[4]; if(w[1]) begin m[4][3:2]<=m[5][1:0]; end n<= w==3 ? m[S] : m[S-1]; end assign q=n[a], r=m[S][~a]; assign e=m[5]==m[4]; endmodule
