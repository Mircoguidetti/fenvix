// t rst_n clk=2
// typical NPU post-processing: per lane pipeline w/ stall, unpacked arrays, signals per stage arrays, enable chain
module t #(parameter L=4, ST=4) (input logic clk, rst_n, vi, ri, input logic signed [L-1:0][15:0] x, input logic signed [15:0] bias, input logic [3:0] sh, input logic [1:0] mode, output logic vo, ro, output logic signed [L-1:0][7:0] y);
 logic [ST:0] v, r; logic signed [31:0] p [1:ST][L]; logic [1:0] md [1:ST]; logic [3:0] s1, s2;
 assign v[0]=vi, r[ST]=ri, ro=r[0], vo=v[ST];
 for (genvar s=0;s<ST;s++) begin : st assign r[s] = ~v[s+1] | r[s+1]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) v[s+1]<=1'b0; else if (r[s]) v[s+1]<=v[s]; end
 always_ff @(posedge clk) begin
  if (r[0] & v[0]) begin md[1]<=mode; s1<=sh; for (int l=0;l<L;l++) p[1][l] <= 32'(signed'(x[l]))*32'sd181 + 32'(bias); end
  if (r[1] & v[1]) begin md[2]<=md[1]; s2<=s1; for (int l=0;l<L;l++) p[2][l] <= md[1]==2'd1 && p[1][l][31] ? 32'sd0 : md[1]==2'd2 && p[1][l] < 0 ? p[1][l] >>> 3 : p[1][l]; end
  if (r[2] & v[2]) begin md[3]<=md[2]; for (int l=0;l<L;l++) p[3][l] <= (p[2][l] + ((32'sd1 <<< s2) >>> 1)) >>> s2; end
  if (r[3] & v[3]) begin md[4]<=md[3]; foreach (p[,l]) p[4][l] <= p[3][l] > 127 ? 127 : p[3][l] < -128 ? -128 : p[3][l]; end
 end
 always_comb foreach (y[l]) y[l] = p[ST][l][7:0];
endmodule
