module fi1(input clk, rst_n, go, we, output logic o); wire g = go & ~o; function automatic logic f(input a, b); return a & b; endfunction
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) o <= f(g, we); else o <= f(g, ~we); endmodule
module fi2(input clk, rst_n, go, we, output logic o, output logic t2); wire g = go & ~o; logic t; function automatic logic f(input a, b); return a & b; endfunction
 always_ff @(posedge clk or negedge rst_n) begin t = g; if (!rst_n) o <= 0; else o <= f(t, ~we); end always_comb t2 = t; endmodule
module fi3(input clk, rst_n, go, we, output logic o); wire g = go & ~o; logic t; 
 always_ff @(posedge clk or negedge rst_n) begin t = g; if (!rst_n) o <= t; else o <= t & ~we; end endmodule
