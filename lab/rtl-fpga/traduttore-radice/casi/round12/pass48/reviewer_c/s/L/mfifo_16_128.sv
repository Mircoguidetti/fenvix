module t #(parameter P = 16, D = 128, W = 32, A = $clog2(D)) (input logic clk, rst_n, input logic [P-1:0] v, input logic [P-1:0][W-1:0] d, input logic [$clog2(P):0] pop, output logic [P-1:0][W-1:0] q, output logic [A:0] cnt, output logic rdy);
  logic [W-1:0] m [D]; logic [A-1:0] wp, rp; logic [$clog2(P):0] np; assign rdy = cnt <= D - P; always_comb begin np = '0; for (int i = 0; i < P; i++) np += v[i]; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin wp <= '0; rp <= '0; cnt <= '0; end else begin if (rdy) wp <= wp + A'(np); rp <= rp + A'(pop); cnt <= cnt + (rdy ? (A+1)'(np) : '0) - (A+1)'(pop); end
  always_ff @(posedge clk) begin int k; k = 0; if (rdy) for (int i = 0; i < P; i++) if (v[i]) begin m[A'(wp + k)] <= d[i]; k++; end end
  always_comb for (int i = 0; i < P; i++) q[i] = m[A'(rp + i)];
endmodule
