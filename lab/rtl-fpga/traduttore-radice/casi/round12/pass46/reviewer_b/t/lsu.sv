module lsu #(L=64, B=4) (input clk, input [1:0] sz, input [$clog2(L)-1:0] off, input we, sx, input [8:0] line, input [63:0] wd, output logic [63:0] rd, input [L*8-1:0] fill, input fv, output logic [L*8-1:0] ev);
 logic [L*8-1:0] m [512]; logic [L*8-1:0] rq; logic [$clog2(L)-1:0] o1; logic [1:0] s1; logic x1; logic [L-1:0] be; logic [L*8-1:0] wx;
 always_comb begin be = L'((1 << (1 << sz)) - 1) << off; wx = '0; for (int i=0;i<L;i++) if (be[i]) wx[8*i +: 8] = wd[8*((i - off) & 7) +: 8]; if (fv) begin be = '1; wx = fill; end end
 always_ff @(posedge clk) begin if (we | fv) for (int i=0;i<L;i++) if (be[i]) m[line][8*i +: 8] <= wx[8*i +: 8]; rq <= m[line]; o1 <= off; s1 <= sz; x1 <= sx; end assign ev = rq;
 always_comb begin automatic logic [63:0] v = 64'(rq >> {o1, 3'b0}); case (s1) 0: rd = {{56{x1 & v[7]}}, v[7:0]}; 1: rd = {{48{x1 & v[15]}}, v[15:0]}; 2: rd = {{32{x1 & v[31]}}, v[31:0]}; 3: rd = v; endcase end
endmodule
