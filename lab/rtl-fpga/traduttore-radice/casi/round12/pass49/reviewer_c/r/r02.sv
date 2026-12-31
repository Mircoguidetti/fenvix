//C r02 clk=2
// width converters by generate if, bit reversal, interleaver by modulo prime, multi write regs, LUT as packed parameter, shuffle with parameters as packed arrays of arrays
module r02 #(parameter int N = 7, parameter logic [N-1:0][2:0] PERM = {3'd3, 3'd6, 3'd1, 3'd0, 3'd5, 3'd2, 3'd4}, parameter logic [0:15][3:0] SB = 64'hC56B90AD3EF84712)(input clk, input [N-1:0][8:0] d, input [2:0] r, input [4:0] sx, input [63:0] pt, output logic [N-1:0][8:0] a, b, output logic [63:0] ct, output logic [8:0] mx, output logic [2:0] at);
  logic [N-1:0][8:0] t; always_comb begin for (int i = 0; i < N; i++) begin t[PERM[i]] = d[i]; end for (int i = 0; i < N; i++) a[i] = t[(i * 3 + int'(r % N)) % N]; end
  always_ff @(posedge clk) for (int i = 0; i < N; i++) if (sx[i % 5]) b[i] <= t[i] + b[(i + 1) % N]; else b[(i * 2) % N] <= d[i];
  function automatic logic [63:0] sp(input logic [63:0] x); logic [63:0] s; for (int i = 0; i < 16; i++) s[4*i +: 4] = SB[x[4*i +: 4]]; for (int i = 0; i < 64; i++) sp[i == 63 ? 63 : (i * 16) % 63] = s[i]; endfunction
  always_ff @(posedge clk) ct <= sp(sp(pt) ^ {8{pt[7:0]}});
  always_comb begin {mx, at} = {d[0], 3'd0}; for (int i = 1; i < N; i++) if (d[i] >= mx) {mx, at} = {d[i], 3'(i)}; end
endmodule
