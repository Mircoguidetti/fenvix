module t(input clk, input [7:0] a, input [7:0] b, output logic [7:0] y [2], output logic [7:0] z);
 typedef struct packed {logic [7:0] p, q;} s_t; s_t m [2]; logic [7:0] g;
 function automatic s_t f(input [7:0] x); g = g + x; f.p = g; f.q = x; endfunction
 always_ff @(posedge clk) begin m <= '{f(a), '{p: g, q: b}}; y <= '{m[0].p, m[1].q ^ m[1].p}; end
 assign z = g;
endmodule
