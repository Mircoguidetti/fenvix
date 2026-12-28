module barrel(input clk, input [63:0] a, input [5:0] s, input [1:0] m, output logic [63:0] y, output logic [6:0] lz, pc, output logic [63:0] g);
  logic [63:0] r; always_comb case(m) 0: r=a<<s; 1: r=a>>s; 2: r=$signed(a)>>>s; 3: r=(a<<s)|(a>>(64-s)); endcase
  always_ff @(posedge clk) y<=r; always_comb begin lz=64; for(int i=0;i<64;i++) if(r[i]) lz=63-i; pc=$countones(r); g=r^(r>>1); end
endmodule
