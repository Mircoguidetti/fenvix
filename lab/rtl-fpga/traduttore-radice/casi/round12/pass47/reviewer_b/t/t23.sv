module t23 #(parameter D = 512) (input logic clk, rst, w, input logic [$clog2(D)-1:0] a, input logic [31:0] d, k, km, output logic h, mh, output logic [$clog2(D)-1:0] ix); logic [31:0] t [D], tm [D]; logic [D-1:0] v, m;
  for (genvar i = 0; i < D; i++) begin : e always_ff @(posedge clk) begin if (w && a == i) begin t[i] <= d; tm[i] <= km; end if (rst) v[i] <= 0; else if (w && a == i) v[i] <= 1; end assign m[i] = v[i] && ((k ^ t[i]) & tm[i]) == 0; end
  always_comb begin ix = '0; for (int i = D - 1; i >= 0; i--) if (m[i]) ix = i; h = |m; mh = |(m & (m - 1)); end
endmodule
