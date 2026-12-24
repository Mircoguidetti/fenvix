module t(input clk, input [7:0] a, input [7:0] b, output logic [7:0] y [2]);
 function automatic logic [7:0] f(input [7:0] x); logic [7:0] n; n = x; for (int i=0;i<3;i++) if (x[i]) n = n + 8'd3; return n ^ 8'h55; endfunction
 always_ff @(posedge clk) y <= '{f(a) + f(b), 8'(f(f(a)) - f(8'd1))};
endmodule
