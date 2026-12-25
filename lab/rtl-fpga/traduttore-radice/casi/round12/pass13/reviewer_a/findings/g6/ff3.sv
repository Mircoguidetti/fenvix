module ff3(input clk, input [7:0] a, output logic [7:0] y, z); wire dbg = 0; wire on = 1;
 function automatic f(input x); /*verilator no_inline_task*/ f = x ^ y[0]; endfunction
 always_ff @(posedge clk iff (dbg && f(a[0]))) z <= a;
 always_ff @(posedge clk or posedge on) if (on) y <= 3; else y <= a; endmodule
