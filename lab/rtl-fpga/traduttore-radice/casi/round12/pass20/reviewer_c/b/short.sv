module t_short(input clk, input [7:0] a, output logic [7:0] o, output logic p);
 logic [7:0] n; function logic inc(input x); n = n + 1; return x; endfunction
 initial n = 0;
 always_ff @(posedge clk) begin p <= a[0] && inc(a[1]); o <= a; if (a[2] || inc(a[3])) o <= n; end endmodule
