module ff2(input clk, input [7:0] a, output logic [7:0] y, z); wire dbg = 0; wire on = 1; real r; string s;
 function automatic [7:0] f(input [7:0] x); /*verilator no_inline_task*/ f = x + y; endfunction
 always_ff @(posedge clk) if (dbg) z <= f(a);
 always_ff @(posedge clk or posedge on) if (on) y <= 3; else y <= a; endmodule
