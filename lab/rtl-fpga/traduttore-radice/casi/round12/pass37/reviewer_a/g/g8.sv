module g8(input logic clk, input logic [31:0] a, input logic [7:0] k, output logic [31:0] y, output logic [7:0] n, output logic f);
 function automatic logic [7:0] sb(input logic [7:0] x); logic [7:0] r; r='0; for (int i=0;i<8;i++) if (x[i]) r^=8'(8'h1d<<i)^8'(x>>(8-i)); return r; endfunction
 task automatic step(inout logic [31:0] v, input logic [7:0] kk, output logic q); v={v[23:0],v[31:24]^kk}; q=^v; endtask
 always_ff @(posedge clk) begin logic [31:0] t; logic q; t=a; f<=0; for (int i=0;i<4;i++) begin step(t,k^8'(i),q); if (q) begin f<=1; break; end t[7:0]=sb(t[7:0]); end y<=t; end
 always_comb begin n=0; for (int i=31;i>=0;i--) begin if (a[i]) break; n++; end end
endmodule
