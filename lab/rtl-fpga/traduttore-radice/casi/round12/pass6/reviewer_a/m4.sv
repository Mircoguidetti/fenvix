module t(input clk, input rst_n, input [7:0] a, output logic [7:0] y, output logic [7:0] x);
 function automatic logic [7:0] f(input int n); if (n == 0) f = x; else f = f(n-1) ^ {x[6:0], x[7]}; endfunction
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin x <= 1; y <= 0; end else begin x <= x * 3 + a; y <= f(2); end
endmodule
