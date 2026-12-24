module t(input clk, input [7:0] a, input [7:0] b, output logic [7:0] y [2], output logic [7:0] z);
 logic [7:0] g; wire [7:0] w = {g[3:0], g[7:4]};
 function automatic logic [7:0] f(input [7:0] x); g = {g[6:0], g[7]^g[5]^x[0]}; return g; endfunction
 always_ff @(posedge clk) y <= '{b, {w[3:0], 4'd0} ^ f(a)};
 assign z = g;
endmodule
