// permutation worked out by a function for each bit, then check nodes with minimum and sign
module ldp #(parameter N=SIZE, D=8, M=N/D)(input logic clk, input logic v, input logic signed [N-1:0][5:0] l, output logic signed [N-1:0][5:0] e, output logic ok);
  function automatic int pi(int i); int r; r = i; for (int k = 0; k < 3; k++) r = (r * 37 + 11 + k) % N; return r; endfunction
  logic [M-1:0] par; for (genvar m = 0; m < M; m++) begin : c logic [5:0] a [D]; logic [4:0] m1, m2; logic [$clog2(D)-1:0] im; logic [D-1:0] sg; 
    for (genvar d = 0; d < D; d++) assign sg[d] = l[pi(m*D+d)][5], a[d] = sg[d] ? -l[pi(m*D+d)] : l[pi(m*D+d)];
    always_comb begin m1 = '1; m2 = '1; im = 0; for (int d = 0; d < D; d++) if (a[d] < m1) begin m2 = m1; m1 = a[d][4:0]; im = d; end else if (a[d] < m2) m2 = a[d][4:0]; end assign par[m] = ^sg;
    for (genvar d = 0; d < D; d++) always_ff @(posedge clk) if (v) e[pi(m*D+d)] <= (par[m] ^ sg[d]) ? -{1'b0, im == d ? m2 : m1} : {1'b0, im == d ? m2 : m1}; end
  always_ff @(posedge clk) ok <= ~|par;
endmodule
