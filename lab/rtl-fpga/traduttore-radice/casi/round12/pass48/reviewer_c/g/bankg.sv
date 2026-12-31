module t #(parameter N = 128, W = 16, D = 64) (input logic clk, rst, input logic [N-1:0] v, input logic [N-1:0][W-1:0] d, input logic [N-1:0] rdy, output logic [N-1:0][W-1:0] q, output logic [N-1:0] e);
  logic [N-1:0][W-1:0] m [D]; logic [$clog2(D)-1:0] wp [N], rp [N];
  for (genvar i = 0; i < N; i++) begin : g always_ff @(posedge clk) if (rst) begin wp[i] <= '0; rp[i] <= '0; end else begin if (v[i]) begin m[wp[i]][i] <= d[i]; wp[i] <= wp[i] + 1; end if (rdy[i] && wp[i] != rp[i]) rp[i] <= rp[i] + 1; end
    assign q[i] = m[rp[i]][i], e[i] = wp[i] == rp[i]; end
endmodule
