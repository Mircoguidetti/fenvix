// stochastic rounding with lfsr, shifter with sticky through function with output
module g08 (input logic clk, rst_n, input logic [31:0] x, input logic [4:0] sh, input logic [1:0] mode, output logic [31:0] y, output logic inexact);
 logic [15:0] l; function automatic void rnd(input logic [31:0] a, input logic [4:0] s, input logic [1:0] m, input logic [15:0] r, output logic [31:0] o, output logic ix); logic [31:0] lo, half; lo = a & ((32'd1 << s) - 1); half = s==0 ? '0 : 32'd1 << (s-1); ix = lo != 0; o = a >> s; case (m) 2'd0:; 2'd1: o += 32'(lo > half || (lo==half && s!=0 && o[0])); 2'd2: o += 32'(ix); 2'd3: o += 32'(lo > (32'(r) & ((32'd1<<s)-1)) && ix); endcase endfunction
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) l<=16'hACE1; else l<={l[14:0], l[15]^l[13]^l[12]^l[10]};
 always_ff @(posedge clk) begin logic [31:0] t; logic i; rnd(x,sh,mode,l,t,i); y<=t; inexact<=i; end
endmodule
