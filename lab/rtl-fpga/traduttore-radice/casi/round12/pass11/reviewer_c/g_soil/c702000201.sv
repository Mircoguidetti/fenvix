module c702000201(input clk, input [65:0] a, b, input [5:0] s, input e, f, output logic [95:0] o0, output logic [31:0] o1, output logic [63:0] o2, output logic [199:0] o3, output logic [95:0] o4, output logic [95:0] o5, output logic [140:0] o6);
  function automatic logic [65:0] sw(input logic [65:0] v); sw = v; if (v[0]) sw = v + 66'd9; endfunction
  always_comb begin
    automatic logic [65:0] m; automatic logic [65:0] n;
        m = ((b | a) + (-a)); n = (b + a);
    m[s] = f;
    if (s[0]) n[65] = e;
    o0 = m[65 -: 8] + 8'd1;
    o1 = n / 66'd7;
    o2 = {n[64:0], n[65]};
    o3 = $signed(n) < $signed((a + b));
    o4 = {3{n[65:44]}};
    o5 = m / 66'd7;
    o6 = n == (n | b);
  end
endmodule
