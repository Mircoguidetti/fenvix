// posit/minifloat round, tie to even, saturate, all in one function with loops and return
module t(input clk, input signed [31:0] x, input [4:0] sh, output logic [7:0] y, output logic signed [7:0] z);
 function automatic logic signed [7:0] rq(input logic signed [31:0] v, input logic [4:0] s); logic signed [32:0] t; logic r, st; if (s==0) begin t=v; end else begin r=v[s-1]; st=|(v & ((32'd1<<(s-1))-1)); t = (v>>>s); t += 33'(r & (st | t[0])); end if (t>127) return 127; if (t<-128) return -128; return t[7:0]; endfunction
 function automatic logic [7:0] mf(input logic signed [31:0] v); logic [31:0] m; int e; if (v==0) return 0; m = v<0 ? -v : v; e=0; for (int i=0;i<32;i++) if (m[i]) e=i; m = e>3 ? m>>(e-3) : m<<(3-e); return {v[31], 4'(e>14?15:e+1), m[2:0]}; endfunction
 always_ff @(posedge clk) begin y<=mf(x); z<=rq(x,sh); end
endmodule
