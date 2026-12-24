module t(input clk, input [7:0] a, output logic [7:0] y, output logic [7:0] x);
 wire [7:0] w = x + 8'd3;
 function automatic logic [7:0] f(input int n); if (n == 0) f = w; else f = f(n-1) + w; endfunction
 always_ff @(posedge clk) begin x <= x + a; y <= f(3) + w; end
endmodule
