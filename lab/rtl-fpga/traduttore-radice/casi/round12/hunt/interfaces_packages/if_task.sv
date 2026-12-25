interface tif(input clk); logic [7:0] q; logic [1:0] n; task put(input [7:0] v); q <= v; n <= n + 1; endtask function automatic [7:0] peek(input logic i); return i ? ~q : q; endfunction endinterface
module drv(tif t, input [7:0] v, input e); always_ff @(posedge t.clk) if (e) t.put(v); endmodule
module if_task(input clk, input [7:0] v, input e, i, output [7:0] o, output [1:0] n); tif t(clk); drv d(t, v, e); assign o = t.peek(i); assign n = t.n; endmodule
