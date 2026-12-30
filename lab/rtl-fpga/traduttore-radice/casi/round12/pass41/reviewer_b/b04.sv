module b04(input logic clk, input logic [7:0] a, b, c, input logic [1:0] p, output logic [7:0] o);
 logic [7:0] t [4]; logic [7:0] r [4]; logic [7:0] x;
 task automatic tk(inout logic [7:0] t [4], inout logic [7:0] x); case (a[1:0]) 0: begin t[p] = x; end 1: begin if (c[4]) return; end 2: ; default: begin x = t[p]; if (p==3) return; end endcase t[p] = t[1]; endtask
 always_comb begin x = b; for (int i=0;i<4;i++) t[i] = r[i]; if (c[1]) tk(t,x); x = a; if (c[0]) tk(t,x); end
 always_ff @(posedge clk) for (int i=0;i<4;i++) r[i] <= t[i]; assign o = r[p] ^ x;
endmodule
