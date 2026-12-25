module c702000164(input clk, input [79:0] a, b, input [5:0] s, input e, f, output logic [31:0] o0, output logic [31:0] o1, output logic [199:0] o2, output logic [199:0] o3, output logic [95:0] o4, output logic [63:0] o5, output logic [140:0] o6);
  function automatic logic [79:0] sw(input logic [79:0] v); sw = v; if (v[0]) sw = v + 80'd9; endfunction
  always_comb begin
    automatic logic [79:0] m; automatic logic [79:0] n;
        m = (-(b + a)); n = (a - a);
    if (f) n[38:9] = 30'(b);
    for (int i = 0; i < 2; i++) n = b;
    n[79] = e;
    for (int i = 0; i < 3; i++) m = sw(a);
    if (f) m[s] = f;
    o0 = 200'(b);
    o1 = {3{m[79:79]}};
    o2 = m / 80'd7;
    o3 = {2{(n - m)}};
    o4 = {2{n}};
    o5 = {a[2:0], (m | n)} >> s;
    o6 = {m[78:0], m[79]};
  end
endmodule
