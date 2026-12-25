// top=t clocks=clk=2
module t(input clk, rst, start, input [31:0] a, b, output logic [31:0] g, output logic busy, output logic [31:0] sq, output logic [15:0] rt, output logic [31:0] lcm_, output logic [4:0] lz);
 logic [31:0] x,y; always_ff @(posedge clk) if (rst) begin busy<=0; g<=0; x<=0; y<=0; end else if (!busy) begin if (start) begin x<=a; y<=b; busy<=1; end end else if (y==0) begin g<=x; busy<=0; end else begin if (x>=y) x<=x-y; else begin x<=y; y<=x; end end
 function automatic [15:0] isqrt(input [31:0] v); logic [31:0] r, b, t; r=0; b=32'h40000000; t=v; for (int i=0;i<16;i++) begin if (t>=(r|b)) begin t-=r|b; r=(r>>1)|b; end else r>>=1; b>>=2; end return r[15:0]; endfunction
 assign rt=isqrt(a); assign sq=32'(rt)*rt;
 function automatic logic [4:0] lzc(input [31:0] v); for (int i=31;i>=0;i--) if (v[i]) return 5'(31-i); return 5'd31; endfunction assign lz=lzc(a);
 function automatic [31:0] gray2(input [31:0] v); logic [31:0] o; o=v; o^=o>>16; o^=o>>8; o^=o>>4; o^=o>>2; o^=o>>1; return o; endfunction assign lcm_=gray2(b);
endmodule
