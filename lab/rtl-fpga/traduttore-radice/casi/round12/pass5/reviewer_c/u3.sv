module u3(input [3:0] x, z, input [7:0] a, b, output logic [7:0] y, w);
  logic [7:0] t [0:3];
  function automatic [7:0] pick(input [3:0] s, input [7:0] p, q);
    logic [7:0] v; v = p;
    for (int i = 0; i < 4; i++) begin if (s[i]) begin v = v + q; if (v[7]) return v; end else if (v[0]) continue; v = v ^ 8'h11; end
    return ~v;
  endfunction
  always_comb begin
    for (int i = 0; i < 4; i++) t[i] = pick(x ^ i[3:0], a, b);
    if (z[0]) for (int i = 0; i < 4; i++) begin if (z[1] && i == 2) break; t[i] = t[3 - i]; end
    y = t[z[3:2]]; w = pick(z, t[0], t[1]);
  end
endmodule
