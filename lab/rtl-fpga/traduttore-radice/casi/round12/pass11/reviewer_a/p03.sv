module p03(input clk, rst, input [63:0] key, input [7:0] pt, input v, output logic [7:0] ct, output logic rdy);
 logic [7:0] S [256]; logic [7:0] i, j, t; logic [8:0] n; logic [1:0] st;
 always_ff @(posedge clk) if (rst) begin st <= 0; n <= 0; i <= 0; j <= 0; rdy <= 0; end else case (st)
  0: begin S[n[7:0]] <= n[7:0]; n <= n + 1; if (n == 255) begin st <= 1; n <= 0; end end
  1: begin t = S[n[7:0]]; j <= j + t + key[n[2:0]*8 +: 8]; S[n[7:0]] <= S[j + t + key[n[2:0]*8 +: 8]]; S[j + t + key[n[2:0]*8 +: 8]] <= t; n <= n + 1; if (n == 255) begin st <= 2; j <= 0; end end
  default: if (v) begin t = S[i + 8'd1]; i <= i + 1; j <= j + t; S[i + 8'd1] <= S[j + t]; S[j + t] <= t; ct <= pt ^ S[t + S[j + t]]; rdy <= 1; end else rdy <= 0; endcase
endmodule
