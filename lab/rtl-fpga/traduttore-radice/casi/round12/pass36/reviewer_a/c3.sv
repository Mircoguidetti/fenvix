// arrays of structs with unpacked members, memory of structs, nested functions, 2D memories
package p3; typedef struct packed { logic signed [15:0] re, im; } cx; function automatic cx cmul(cx a, cx b); cx r; logic signed [32:0] t, u; t = a.re*b.re - a.im*b.im; u = a.re*b.im + a.im*b.re; r.re = 16'((t + 33'sd16384) >>> 15); r.im = 16'((u + 33'sd16384) >>> 15); return r; endfunction
 function automatic cx cadd(cx a, cx b, logic s); return '{re: s ? a.re-b.re : a.re+b.re, im: s ? a.im-b.im : a.im+b.im}; endfunction endpackage
module c3 import p3::*; (input logic clk, input cx a, b, w, input logic [2:0] wa, ra, input logic we, bk, output cx x, y, output cx [1:0] rd, output logic signed [15:0] mm);
 cx m [2][8]; cx t; always_comb t = cmul(b, w); 
 always_ff @(posedge clk) begin x <= cadd(a,t,0); y <= cadd(a,t,1); if (we) begin m[bk][wa] <= x; m[~bk][wa].im <= y.re; end rd[0] <= m[bk][ra]; rd[1].re <= m[!bk][ra].im; rd[1].im <= m[0][ra].re + m[1][ra].re; mm <= m[bk][wa].re > $signed(16'h7000) ? 16'h7000 : m[bk][wa].re; end
endmodule
