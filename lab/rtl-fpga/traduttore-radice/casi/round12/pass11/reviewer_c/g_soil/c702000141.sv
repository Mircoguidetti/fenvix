module c702000141(input clk, input [99:0] a, b, input [5:0] s, input e, f, output logic [140:0] o0, output logic [31:0] o1, output logic [95:0] o2, output logic [199:0] o3, output logic [199:0] o4, output logic [63:0] o5, output logic [63:0] o6);
  function automatic logic [99:0] sw(input logic [99:0] v); sw = v; if (v[0]) sw = v + 100'd9; endfunction
  always_comb begin
    automatic logic [99:0] m; automatic logic [99:0] n;
        m = (e ? (b * 100'd3) : a); n = a;
    m = (e ? (-n) : (e ? m : a));
    m = (~(~a));
    if (e) n[99] = e;
    for (int i = 0; i < 3; i++) m = (m ^ b);
    o0 = &n;
    o1 = {m[98:0], m[99]};
    o2 = {2{(b ^ a)}};
    o3 = (~n) == (n + n);
    o4 = ^m;
    o5 = n % 100'd1000003;
    o6 = n[99 -: 8] + 8'd1;
  end
endmodule
