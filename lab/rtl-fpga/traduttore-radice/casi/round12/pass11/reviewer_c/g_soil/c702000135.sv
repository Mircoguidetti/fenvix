module c702000135(input clk, input [65:0] a, b, input [5:0] s, input e, f, output logic [63:0] o0, output logic [63:0] o1, output logic [95:0] o2, output logic [31:0] o3, output logic [140:0] o4, output logic [140:0] o5, output logic [140:0] o6);
  function automatic logic [65:0] sw(input logic [65:0] v); sw = v; if (v[0]) sw = v + 66'd9; endfunction
  always_comb begin
    automatic logic [65:0] m; automatic logic [65:0] n;
        m = b; n = (b - b);
    m[65] = e;
    o0 = 200'((~m));
    o1 = {(~a), a[3:0]};
    o2 = $signed(n) >>> s;
    o3 = {n[64:0], n[65]};
    o4 = (a ^ b) < (n ^ a);
    o5 = m < a;
    o6 = n / 66'd7;
  end
endmodule
