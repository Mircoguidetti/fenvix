//C clk=2
module statfn(input clk, input [7:0] a, input e, output logic [7:0] q, output [7:0] y); 
 function automatic int unsigned prio(input logic [7:0] x); int r; r = -1; for (int i = 0; i < 8; i++) begin if (!x[i]) continue; r = i; break; end return r; endfunction
 task automatic add(input logic [7:0] x, inout logic [7:0] s); s += x; if (s > 100) s -= 100; endtask
 always_ff @(posedge clk) begin automatic logic [7:0] t = q; add(a, t); if (e) add(t, t); q <= t; end assign y = prio(a) + 1; endmodule
