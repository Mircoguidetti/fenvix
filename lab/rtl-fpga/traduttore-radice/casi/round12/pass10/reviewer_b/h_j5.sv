module j5(input clk, input [7:0] a, input [2:0] s, output logic [7:0] y, z, w); function automatic [7:0] dv(input [7:0] n, d); return n / d; endfunction
 always_ff @(posedge clk) y <= dv(a, a);
 always_comb begin automatic logic [7:0] k; k = a; z = k / a; end
 always_ff @(posedge clk) begin automatic logic [7:0] m; m = a + 8'(s); w <= (a + 8'(s)) / m; end endmodule
