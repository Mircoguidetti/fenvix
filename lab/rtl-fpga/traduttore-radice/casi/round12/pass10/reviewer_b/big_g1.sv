module g1(input clk, input st, input [127:0] h, x, output logic [127:0] y); // GHASH
 function automatic [127:0] gf(input [127:0] a, b); logic [127:0] z, v; z='0; v=b; for (int i=127;i>=0;i--) begin if (a[i]) z^=v; v = v[0] ? (v>>1)^{8'he1,120'd0} : v>>1; end return z; endfunction
 always_ff @(posedge clk) if (st) y<='0; else y<=gf(y^x,h); endmodule
