
module fn_ref (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
logic [15:0] m [4]; function automatic void f(ref logic [15:0] k [4], input logic [15:0] w); k[0] = w; endfunction always_comb begin foreach (m[i]) m[i] = e; f(m, d); y = m[a[1:0]]; end
endmodule
