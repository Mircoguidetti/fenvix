module c702000218(input clk, input [126:0] a, b, input [5:0] s, input e, f, output logic [95:0] o0, output logic [140:0] o1, output logic [63:0] o2, output logic [140:0] o3, output logic [140:0] o4, output logic [31:0] o5, output logic [95:0] o6);
  function automatic logic [126:0] sw(input logic [126:0] v); sw = v; if (v[0]) sw = v + 127'd9; endfunction
  always_comb begin
    automatic logic [126:0] m; automatic logic [126:0] n;
        m = ((a << s) + a); n = (a * 127'd5);
    n = b;
    n[123:122] = 2'(b);
    for (int i = 0; i < 2; i++) m = $signed($signed(n) >>> s);
    if (e) m = sw((~a));
    if (e) m[76:39] = 38'(b);
    o0 = (n + m) < (n + m);
    o1 = $countones((m << s));
    o2 = {a[2:0], a} >> s;
    o3 = n == m;
    o4 = {m, a[3:0]};
    o5 = $signed(m) < $signed((a & m));
    o6 = m % 127'd1000003;
  end
endmodule
