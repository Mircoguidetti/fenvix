module c702000124(input clk, input [94:0] a, b, input [5:0] s, input e, f, output logic [63:0] o0, output logic [199:0] o1, output logic [140:0] o2, output logic [199:0] o3, output logic [199:0] o4, output logic [140:0] o5, output logic [140:0] o6);
  function automatic logic [94:0] sw(input logic [94:0] v); sw = v; if (v[0]) sw = v + 95'd9; endfunction
  always_comb begin
    automatic logic [94:0] m; automatic logic [94:0] n;
        m = ((e ? b : a) + (a + a)); n = (a - b);
    if (e) m[94] = e;
    if (s[0]) n[s] = f;
    o0 = m[s -: 1];
    o1 = $signed(n) >>> s;
    o2 = {a[2:0], (b + b)} >> s;
    o3 = n == (n << s);
    o4 = 200'($signed(n));
    o5 = {2{$signed($signed(b) >>> s)}};
    o6 = n[94 -: 8] + 8'd1;
  end
endmodule
