interface ifc; logic [2:0] i; endinterface
module t(input clk, input [2:0] ai, input [7:0] d, input [127:0] w, output logic [7:0] o); logic [2:0] a; always_comb a = ai; typedef enum logic [2:0] {A=1,B=5} e_t; e_t en; struct packed {logic x; logic [2:0] i;} s; logic [2:0] p[8]; ifc b(); logic [7:0] m[8]; logic [15:0] v; always @(posedge clk) begin en <= d[0]?A:B; s<=d; b.i<=d; p[d[7:5]]<=d; end function automatic [3:0] f(input [2:0] x); return x+d[1:0]; endfunction
 always @(posedge clk) begin m[a inside {[1:3]}] <= d; v[a inside {[1:3]}] <= d[1]; o <= m[d[4:2]]; end endmodule
