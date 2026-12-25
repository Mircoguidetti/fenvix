module c702000019(input clk, input [128:0] a, b, input [5:0] s, input e, f, output logic [95:0] o0, output logic [31:0] o1, output logic [31:0] o2, output logic [199:0] o3, output logic [199:0] o4, output logic [140:0] o5, output logic [31:0] o6);
  function automatic logic [128:0] sw(input logic [128:0] v); sw = v; if (v[0]) sw = v + 129'd9; endfunction
  always_comb begin
    automatic logic [128:0] m; automatic logic [128:0] n;
        m = (a | a); n = (a - b);
    if (s[0]) n[128] = e;
    if (f) m[s] = f;
    for (int i = 0; i < 3; i++) m = a;
    n[29:28] = 2'(b);
    o0 = $signed(n) >>> s;
    o1 = &n;
    o2 = 200'(m);
    o3 = (e ? b : n) % 129'd1000003;
    o4 = m / 129'd7;
    o5 = m[128:103];
    o6 = &$signed($signed(m) >>> s);
  end
endmodule
