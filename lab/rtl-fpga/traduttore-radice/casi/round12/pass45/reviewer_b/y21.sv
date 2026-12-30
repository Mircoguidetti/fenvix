module y21(input clk, en, input [7:0] a, b, output logic [5:0] y, q [2]);
 function automatic logic [5:0] f(input logic [2:0] d); logic [5:0] v, w; v = d; w = 1; if (v == 7) begin for (int i = 0; i < 4; i++) {v, w} = {3{v}}; v = (d | v[5:2]) - v; end return v; endfunction
 always_comb begin y = f(a); end always_ff @(posedge clk or negedge en) if (!en) q <= '{default: '0}; else if (b[1:0] == 1) q[0] <= f(a << b[2:0]);
endmodule
