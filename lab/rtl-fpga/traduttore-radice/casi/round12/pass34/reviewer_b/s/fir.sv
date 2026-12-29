module t #(parameter T=32)(input logic clk, en, cw, input logic [4:0] ca, input logic signed [15:0] cd, x, output logic signed [37:0] y); logic signed [15:0] c [T], z [T]; logic signed [37:0] s; always_comb begin s = 0; foreach (c[i]) s += c[i]*z[i]; end
 always_ff @(posedge clk) begin if (cw) c[ca] <= cd; if (en) begin z[0] <= x; for (int i=1;i<T;i++) z[i] <= z[i-1]; y <= s; end end endmodule
