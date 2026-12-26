//# p6
module t(input clk, input [7:0] a, input [2:0] i, output logic [10:3] o, output logic [0:7] p, output logic [1:0] r, s); logic [10:3] v = 0; logic [0:7] w = 0; always_ff @(posedge clk) begin v[i+3] <= a[0]; w[i] <= a[1]; if (a[7]) v[a[6:4]+3 -: 1] <= a[2]; end assign o = v, p = w, r = v[i+3 +: 1], s = w[i +: 1]; endmodule
