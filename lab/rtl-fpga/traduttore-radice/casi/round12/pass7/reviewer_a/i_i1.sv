module t(input clk, input [7:0] a, input [7:0] b, output logic [7:0] y [2]);
 function logic [7:0] f(input [7:0] x); static logic [7:0] n; n = n + x; f = n ^ 8'h55; endfunction
 always_ff @(posedge clk) y <= '{f(a) + f(b), 8'(f(a) - f(8'd1))};
endmodule
