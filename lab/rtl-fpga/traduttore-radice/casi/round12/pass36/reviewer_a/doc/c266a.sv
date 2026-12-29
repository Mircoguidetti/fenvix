module t(input logic clk, input logic [1:0] w, input logic [7:0] d, output logic [7:0] q, output logic z); logic [7:0] a; function automatic logic f(input logic x); return x ^ a[5]; endfunction
 always_comb begin a = d; end always @* z = f(a[2]); always_ff @(posedge clk) q<=a; endmodule
