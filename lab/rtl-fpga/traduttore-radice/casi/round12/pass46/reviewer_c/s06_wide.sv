module s06 #(parameter W = 4096) (input logic clk, input logic [W-1:0] x, y, input logic [$clog2(W)-1:0] r, input logic [1:0] op, output logic [W-1:0] q, output logic [$clog2(W):0] pc, output logic [$clog2(W)-1:0] lo, output logic none, output logic [W/32-1:0] eq, output logic par);
  function automatic logic [$clog2(W):0] cnt(input logic [W-1:0] v); logic [$clog2(W):0] t [W/16]; for (int i = 0; i < W/16; i++) t[i] = $countones(v[16*i +: 16]); for (int s = W/32; s > 0; s >>= 1) for (int i = 0; i < s; i++) t[i] = t[2*i] + t[2*i+1]; return t[0]; endfunction
  logic [2*W-1:0] dd; assign dd = {x, x} >> r; logic [$clog2(W)-1:0] l; logic z;
  always_comb begin z = 1; l = 0; for (int i = 0; i < W; i++) if (x[i]) begin l = i; z = 0; break; end end
  always_ff @(posedge clk) begin case (op) 0: q <= dd[W-1:0]; 1: q <= x + y; 2: q <= (x & y) | (~x & q); default: q <= x - y; endcase pc <= cnt(x ^ y); lo <= l; none <= z; for (int i = 0; i < W/32; i++) eq[i] <= x[32*i +: 32] == y[32*i +: 32]; par <= ^x; end
endmodule
