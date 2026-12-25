module c702000187(input clk, input [128:0] a, b, input [5:0] s, input e, f, output logic [63:0] o0, output logic [199:0] o1, output logic [140:0] o2, output logic [63:0] o3, output logic [31:0] o4, output logic [31:0] o5, output logic [63:0] o6);
  function automatic logic [128:0] sw(input logic [128:0] v); sw = v; if (v[0]) sw = v + 129'd9; endfunction
  always_comb begin
    automatic logic [128:0] m; automatic logic [128:0] n;
        m = b; n = (a ^ b);
    if (a > b) m = (a ^ (n | m));
    if (e) n = sw((-n));
    m[77:74] = 4'(b);
    n[90:54] = 37'(b);
    o0 = $signed(n) < $signed((e ? m : a));
    o1 = {<<{n}};
    o2 = |(m >> 128);
    o3 = 200'($signed(m));
    o4 = $signed(n) < $signed((m | b));
    o5 = n % 129'd1000003;
    o6 = {3{n[128:39]}};
  end
endmodule
